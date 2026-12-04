import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import '../models/models.dart';
import '../services/photo_cache.dart';
import '../services/sound_service.dart';
import '../services/widget_service.dart';

class AppState extends ChangeNotifier {
  AppState({SharedPreferences? preferences}) : _prefs = preferences {
    // Reloads (or clears) My Vehicles on every sign-in/sign-out, not just
    // once at construction — AppState is built before the user has signed
    // in at all, and this also has to react to a later sign-out from
    // Profile. Guarded internally: widget tests construct AppState without
    // Firebase ever being initialized, so a Firestore error here must never
    // escape and fail the test.
    try {
      _authSub = FirebaseAuth.instance.authStateChanges().listen(
        _onAuthChanged,
      );
    } catch (e) {
      debugPrint('Firebase Auth unavailable: $e');
    }
    final prefs = _prefs;
    if (prefs == null) return;
    final storedLang = prefs.getString(_languageKey);
    if (storedLang != null) {
      _language = AppLanguage.values.firstWhere(
        (l) => l.name == storedLang,
        orElse: () => _language,
      );
    }
    _onboardingComplete = prefs.getBool(_onboardingCompleteKey) ?? false;
    WidgetService.syncSession(signedIn: _isSignedIn, locked: _locked);
  }

  StreamSubscription<User?>? _authSub;

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  void _onAuthChanged(User? user) {
    if (user == null) {
      final alreadyEmpty = _userVehicles.isEmpty && _profile.name.isEmpty;
      if (alreadyEmpty) return;
      _userVehicles.clear();
      _profile = const UserProfile();
      notifyListeners();
      return;
    }
    unawaited(_loadUserVehicles());
    unawaited(_loadProfile());
  }

  /// Vehicles live under the signed-in user's own subcollection — scoped by
  /// [FirebaseAuth] uid, not just a flat open collection, so one account
  /// never sees another's garage. Matches the Firestore rules in
  /// firestore.rules.
  CollectionReference<Map<String, dynamic>>? get _vehiclesCollection {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('vehicles');
  }

  /// The signed-in user's own root document — name/phone/photo live here
  /// directly, as opposed to the `vehicles` subcollection underneath it.
  DocumentReference<Map<String, dynamic>>? get _userDoc {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid);
  }

  static const _languageKey = 'app_language';
  static const _onboardingCompleteKey = 'onboarding_complete';

  /// Read ahead of app construction so `main()` can route straight to
  /// onboarding on first run instead of through the splash screen.
  static bool readOnboardingComplete(SharedPreferences preferences) =>
      preferences.getBool(_onboardingCompleteKey) ?? false;

  final SharedPreferences? _prefs;

  AppLanguage _language = AppLanguage.en;
  bool _onboardingComplete = false;
  bool _isSignedIn = false;
  bool _locked = true;
  bool _pushNotificationsEnabled = true;
  bool _soundEnabled = true;
  final List<ChatMessage> _chatMessages = [];
  final Map<Product, int> _cart = {};
  // Starts empty — real entries come only from FCM pushes, wired in
  // main() via FirebaseMessagingService's onNotification callback.
  final List<AppNotification> _notifications = [];
  final List<TestDriveBooking> _testDriveBookings = [];
  ServiceTicket? _activeServiceTicket;
  int _loyaltyPoints = 1250;
  final List<LoyaltyTransaction> _loyaltyTransactions = [
    ...MockData.seedLoyaltyTransactions,
  ];
  final List<SharedKey> _sharedKeys = [];
  // Profile > My Vehicles — starts empty; only what the customer actually
  // adds shows up here. Separate from the demo Vehicle fleet in MockData,
  // which still powers the Garage tab and every other vehicle-dependent
  // screen (SOS, service booking, remote connect, ...).
  final List<UserVehicle> _userVehicles = [];
  // Profile > Edit Profile — empty until the user fills it in themselves;
  // there's no signup form to seed it from (auth is anonymous).
  UserProfile _profile = const UserProfile();

  AppLanguage get language => _language;
  bool get onboardingComplete => _onboardingComplete;
  bool get isSignedIn => _isSignedIn;
  bool get locked => _locked;
  bool get pushNotificationsEnabled => _pushNotificationsEnabled;
  bool get soundEnabled => _soundEnabled;
  List<ChatMessage> get chatMessages => List.unmodifiable(_chatMessages);
  Map<Product, int> get cart => Map.unmodifiable(_cart);
  int get cartItemCount => _cart.values.fold(0, (sum, qty) => sum + qty);
  double get cartTotal =>
      _cart.entries.fold(0.0, (sum, e) => sum + e.key.price * e.value);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  List<TestDriveBooking> get testDriveBookings =>
      List.unmodifiable(_testDriveBookings);
  ServiceTicket? get activeServiceTicket => _activeServiceTicket;
  int get loyaltyPoints => _loyaltyPoints;
  List<LoyaltyTransaction> get loyaltyTransactions =>
      List.unmodifiable(_loyaltyTransactions);
  String get loyaltyTier {
    if (_loyaltyPoints >= 3000) return 'gold';
    if (_loyaltyPoints >= 1000) return 'silver';
    return 'bronze';
  }

  List<SharedKey> get sharedKeys => List.unmodifiable(_sharedKeys);
  List<UserVehicle> get userVehicles => List.unmodifiable(_userVehicles);
  UserProfile get profile => _profile;

  void addNotification(AppNotification notification) {
    _notifications.insert(0, notification);
    notifyListeners();
  }

  void addUserVehicle(UserVehicle vehicle) {
    // Local state updates immediately — the Firestore write and the local
    // photo cache write both happen in the background so adding a vehicle
    // never waits on the network or on disk I/O.
    _userVehicles.add(vehicle);
    notifyListeners();
    _vehiclesCollection
        ?.doc(vehicle.id)
        .set({
          'name': vehicle.name,
          'plate': vehicle.plate,
          if (vehicle.imageBase64 != null) 'imageBase64': vehicle.imageBase64,
        })
        .catchError((e) => debugPrint('Failed to save vehicle to Firestore: $e'));
    unawaited(_cacheVehiclePhoto(vehicle));
  }

  void removeUserVehicle(String id) {
    _userVehicles.removeWhere((v) => v.id == id);
    notifyListeners();
    _vehiclesCollection
        ?.doc(id)
        .delete()
        .catchError((e) => debugPrint('Failed to delete vehicle from Firestore: $e'));
    unawaited(PhotoCache.vehicles.delete(id));
  }

  /// Writes [vehicle]'s photo to the on-device cache (see [PhotoCache]) so
  /// the UI can read it straight off disk instead of base64-decoding a
  /// Firestore field on every rebuild — reuses an already-cached file
  /// rather than rewriting it every load.
  Future<void> _cacheVehiclePhoto(UserVehicle vehicle) async {
    final base64 = vehicle.imageBase64;
    if (base64 == null) return;
    try {
      final path =
          await PhotoCache.vehicles.existingPath(vehicle.id) ??
          await PhotoCache.vehicles.save(vehicle.id, base64Decode(base64));
      final index = _userVehicles.indexWhere((v) => v.id == vehicle.id);
      if (index == -1) return;
      _userVehicles[index] = _userVehicles[index].copyWith(imageLocalPath: path);
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to cache vehicle photo locally: $e');
    }
  }

  /// Saves the user's name/phone/photo — locally right away, then to
  /// Firestore and the on-device photo cache in the background, mirroring
  /// [addUserVehicle]'s pattern so editing a profile never waits on the
  /// network or on disk I/O.
  void updateProfile({
    required String name,
    required String phone,
    Uint8List? photoBytes,
  }) {
    final photoBase64 = photoBytes == null ? _profile.photoBase64 : base64Encode(photoBytes);
    _profile = _profile.copyWith(name: name, phone: phone, photoBase64: photoBase64);
    notifyListeners();
    _userDoc
        ?.set({
          'name': name,
          'phone': phone,
          if (photoBase64 != null) 'photoBase64': photoBase64,
        }, SetOptions(merge: true))
        .catchError((e) => debugPrint('Failed to save profile to Firestore: $e'));
    // Only re-cache when the photo actually changed — reusing the existing
    // local file otherwise avoids a pointless disk rewrite on every save.
    if (photoBytes != null) {
      unawaited(_cacheProfilePhoto(photoBytes));
    }
  }

  Future<void> _cacheProfilePhoto(Uint8List bytes) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      final path = await PhotoCache.profile.save(uid, bytes);
      _profile = _profile.copyWith(photoLocalPath: path);
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to cache profile photo locally: $e');
    }
  }

  Future<void> _loadProfile() async {
    final doc = _userDoc;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (doc == null || uid == null) return;
    try {
      final snapshot = await doc.get();
      final data = snapshot.data();
      if (data == null) return;
      final photoBase64 = data['photoBase64'] as String?;
      final localPath = photoBase64 == null
          ? null
          : await PhotoCache.profile.existingPath(uid) ??
                await PhotoCache.profile.save(uid, base64Decode(photoBase64));
      _profile = UserProfile(
        name: data['name'] as String? ?? '',
        phone: data['phone'] as String? ?? '',
        photoBase64: photoBase64,
        photoLocalPath: localPath,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to load profile from Firestore: $e');
    }
  }

  Future<void> _loadUserVehicles() async {
    final collection = _vehiclesCollection;
    if (collection == null) return;
    try {
      final snapshot = await collection.get();
      final vehicles = snapshot.docs
          .map(
            (d) => UserVehicle(
              id: d.id,
              name: d.data()['name'] as String? ?? '',
              plate: d.data()['plate'] as String? ?? '',
              imageBase64: d.data()['imageBase64'] as String?,
            ),
          )
          .toList();
      _userVehicles
        ..clear()
        ..addAll(vehicles);
      notifyListeners();
      for (final vehicle in vehicles) {
        unawaited(_cacheVehiclePhoto(vehicle));
      }
    } catch (e) {
      debugPrint('Failed to load vehicles from Firestore: $e');
    }
  }

  void bookTestDrive(TestDriveBooking booking) {
    _testDriveBookings.add(booking);
    notifyListeners();
  }

  void addLoyaltyPoints(
    int points, {
    required String descriptionTk,
    required String descriptionEn,
    required String descriptionRu,
    required List<List<dynamic>> icon,
  }) {
    _loyaltyPoints += points;
    _loyaltyTransactions.insert(
      0,
      LoyaltyTransaction(
        descriptionTk: descriptionTk,
        descriptionEn: descriptionEn,
        descriptionRu: descriptionRu,
        points: points,
        date: DateTime.now(),
        icon: icon,
      ),
    );
    notifyListeners();
  }

  void startServiceTicket(ServiceTicket ticket) {
    _activeServiceTicket = ticket;
    notifyListeners();
  }

  void advanceServiceStep() {
    final ticket = _activeServiceTicket;
    if (ticket == null || ticket.currentStep >= 4) return;
    final nextStep = ticket.currentStep + 1;
    _activeServiceTicket = ticket.copyWith(currentStep: nextStep);
    const stepNotes = [
      (
        tk: 'Ulagyňyz kabul edildi',
        en: 'Your vehicle has been received',
        ru: 'Ваш автомобиль принят',
      ),
      (
        tk: 'Arıza tespiti tamamlandy',
        en: 'Diagnosis completed',
        ru: 'Диагностика завершена',
      ),
      (
        tk: 'Zerur şaýlar çalşyryldy',
        en: 'Required parts have been replaced',
        ru: 'Необходимые детали заменены',
      ),
      (
        tk: 'Ulagyňyz ýuwuldy',
        en: 'Your vehicle has been washed',
        ru: 'Ваш автомобиль вымыт',
      ),
    ];
    final note = stepNotes[nextStep - 1];
    addNotification(
      AppNotification(
        titleTk: 'Servis täzelenmesi',
        titleEn: 'Service update',
        titleRu: 'Обновление сервиса',
        bodyTk: note.tk,
        bodyEn: note.en,
        bodyRu: note.ru,
        icon: HugeIcons.strokeRoundedWrench01,
        time: DateTime.now(),
      ),
    );
  }

  void setLanguage(AppLanguage lang) {
    if (_language == lang) return;
    _language = lang;
    _prefs?.setString(_languageKey, lang.name);
    notifyListeners();
  }

  void completeOnboarding() {
    if (_onboardingComplete) return;
    _onboardingComplete = true;
    _prefs?.setBool(_onboardingCompleteKey, true);
    notifyListeners();
  }

  void resetOnboarding() {
    if (!_onboardingComplete) return;
    _onboardingComplete = false;
    _prefs?.setBool(_onboardingCompleteKey, false);
    notifyListeners();
  }

  void setSignedIn(bool value) {
    if (_isSignedIn == value) return;
    _isSignedIn = value;
    WidgetService.syncSession(signedIn: _isSignedIn, locked: _locked);
    notifyListeners();
  }

  void toggleLock() {
    _locked = !_locked;
    WidgetService.syncSession(signedIn: _isSignedIn, locked: _locked);
    notifyListeners();
  }

  void togglePushNotifications(bool value) {
    _pushNotificationsEnabled = value;
    notifyListeners();
  }

  void toggleSound(bool value) {
    _soundEnabled = value;
    SoundService.instance.enabled = value;
    notifyListeners();
  }

  void addChatMessage(ChatMessage message) {
    _chatMessages.add(message);
    notifyListeners();
  }

  void resetChat() {
    _chatMessages.clear();
    notifyListeners();
  }

  void addToCart(Product product, {int quantity = 1}) {
    _cart[product] = (_cart[product] ?? 0) + quantity;
    notifyListeners();
  }

  void removeFromCart(Product product) {
    final qty = _cart[product];
    if (qty == null) return;
    if (qty <= 1) {
      _cart.remove(product);
    } else {
      _cart[product] = qty - 1;
    }
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  void shareKey(SharedKey key) {
    _sharedKeys.add(key);
    notifyListeners();
  }

  void revokeKey(String id) {
    _sharedKeys.removeWhere((k) => k.id == id);
    notifyListeners();
  }
}
