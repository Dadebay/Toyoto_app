import '../models/models.dart';
import '../theme/app_theme.dart';
import 'package:hugeicons/hugeicons.dart';

class MockData {
  MockData._();

  // Demo fleet. modelAsset is intentionally empty: the prototype's .glb files
  // were third-party branded 3D models and have been removed from the asset
  // bundle. Car3DViewer falls back to an original generic silhouette when
  // modelAsset is empty. paintMaterialName is kept for structural parity with
  // a future in-house model pipeline.
  static final Vehicle voyagerXl = Vehicle(
    model: 'Solstice Voyager XL',
    vin: '5UXCX6C09P9E45678',
    mileageKm: 6250,
    plate: '01 BA 7710',
    fuelPercent: 0.95,
    nextServiceDate: DateTime.now().add(const Duration(days: 48)),
    nextServiceKm: 10000,
    modelAsset: '',
    paintMaterialName: 'body_paint',
    latitude: 37.9601,
    longitude: 58.3908,
    address: 'Bitarap Türkmenistan şaýoly, Aşgabat',
  );

  static final Vehicle sprint340 = Vehicle(
    model: 'Solstice Sprint 340',
    vin: 'WBA5R7C09L7D14926',
    mileageKm: 62300,
    plate: '01 AC 1198',
    fuelPercent: 0.54,
    nextServiceDate: DateTime.now().add(const Duration(days: 5)),
    nextServiceKm: 65000,
    modelAsset: '',
    paintMaterialName: 'body_paint',
    latitude: 37.9452,
    longitude: 58.3701,
    address: 'Görogly köçesi, Aşgabat',
  );

  static final Vehicle apexRs = Vehicle(
    model: 'Solstice Apex RS',
    vin: 'WBS31AZ00PCM56781',
    mileageKm: 9800,
    plate: '01 BB 9042',
    fuelPercent: 0.88,
    nextServiceDate: DateTime.now().add(const Duration(days: 60)),
    nextServiceKm: 15000,
    modelAsset: '',
    paintMaterialName: 'body_paint',
    latitude: 37.9552,
    longitude: 58.3654,
    address: 'Andalyp köçesi, Aşgabat',
  );

  static final Vehicle summitGt = Vehicle(
    model: 'Solstice Summit GT',
    vin: '5YMCY0C08P9J49371',
    mileageKm: 29650,
    plate: '01 BC 1275',
    fuelPercent: 0.71,
    nextServiceDate: DateTime.now().add(const Duration(days: 35)),
    nextServiceKm: 40000,
    modelAsset: '',
    paintMaterialName: 'body_paint',
    latitude: 37.9418,
    longitude: 58.3799,
    address: 'Görogly şaýoly, Aşgabat',
  );

  static final Vehicle myVehicle = apexRs;

  static final List<Vehicle> vehicles = [
    voyagerXl,
    sprint340,
    apexRs,
    summitGt,
  ];

  static final List<Dealer> dealers = [
    const Dealer(
      name: 'CarCare Aşgabat',
      city: 'Aşgabat',
      address: 'Arçabil şaýoly, 88',
      phone: '+993 12 456 789',
      distanceKm: 2.4,
      services: ['showroom', 'service', 'parts'],
    ),
    const Dealer(
      name: 'CarCare Daşoguz',
      city: 'Daşoguz',
      address: 'S.Türkmenbaşy köçesi, 12',
      phone: '+993 322 5 12 34',
      distanceKm: 468,
      services: ['showroom', 'service'],
    ),
    const Dealer(
      name: 'CarCare Balkanabat',
      city: 'Balkanabat',
      address: 'Nebitçi köçesi, 5',
      phone: '+993 222 6 45 10',
      distanceKm: 512,
      services: ['service', 'parts'],
    ),
    const Dealer(
      name: 'CarCare Türkmenabat',
      city: 'Türkmenabat',
      address: 'Görogly köçesi, 34',
      phone: '+993 422 3 78 90',
      distanceKm: 545,
      services: ['showroom', 'service', 'parts'],
    ),
    const Dealer(
      name: 'CarCare Mary',
      city: 'Mary',
      address: 'Mollanepes köçesi, 21',
      phone: '+993 522 4 22 11',
      distanceKm: 358,
      services: ['service'],
    ),
  ];

  static const List<HealthMetric> healthMetrics = [
    HealthMetric(
      key: 'engine',
      icon: HugeIcons.strokeRoundedSettings01,
      score: 96,
    ),
    HealthMetric(
      key: 'transmission',
      icon: HugeIcons.strokeRoundedExchange02,
      score: 91,
    ),
    HealthMetric(key: 'brakes', icon: HugeIcons.strokeRoundedDisc, score: 84),
    HealthMetric(
      key: 'hybrid_battery',
      icon: HugeIcons.strokeRoundedBatteryCharging01,
      score: 89,
    ),
    HealthMetric(key: 'tires', icon: HugeIcons.strokeRoundedTire, score: 78),
    HealthMetric(key: 'adas', icon: HugeIcons.strokeRoundedRadar02, score: 100),
  ];

  static int get overallHealthScore {
    final total = healthMetrics.fold<int>(0, (sum, m) => sum + m.score);
    return (total / healthMetrics.length).round();
  }

  static final List<Product> products = [
    Product(
      nameTk: 'Komple motor',
      nameEn: 'Complete Engine',
      nameRu: 'Двигатель в сборе',
      descriptionTk:
          'Zawod ülňülerine laýyk gelýän doly örülen hereketlendiriji, ýokary öndürijilik we uzak ömür üçin.',
      descriptionEn:
          'Fully rebuilt engine assembly matching factory specifications, built for high performance and long service life.',
      descriptionRu:
          'Полностью собранный двигатель, соответствующий заводским стандартам, для высокой производительности и долгого срока службы.',
      price: 3200,
      imageAsset: 'assets/products/engine.png',
      oemCode: 'OEM-19000-31',
      warrantyMonths: 24,
      stockCount: 4,
    ),
    Product(
      nameTk: 'Şanzyman',
      nameEn: 'Transmission',
      nameRu: 'Коробка передач',
      descriptionTk:
          'Ýumşak geçişli, ygtybarly awtomat şanzyman, gündelik we uzak aralyk sürüş üçin optimirlenen.',
      descriptionEn:
          'Smooth-shifting, reliable automatic transmission optimized for both daily driving and long trips.',
      descriptionRu:
          'Надёжная автоматическая коробка передач с плавным переключением, оптимизированная для города и трассы.',
      price: 1850,
      imageAsset: 'assets/products/transmission.png',
      oemCode: 'OEM-30500-42',
      warrantyMonths: 18,
      stockCount: 6,
    ),
    Product(
      nameTk: 'Diferensial',
      nameEn: 'Differential',
      nameRu: 'Дифференциал',
      descriptionTk:
          'Güýji deň paýlaýan berk gurluşly diferensial, çyglylyga we agyr şertlere durnukly.',
      descriptionEn:
          'Robust differential assembly for even power distribution, built to withstand heavy-duty conditions.',
      descriptionRu:
          'Прочный дифференциал для равномерного распределения крутящего момента, устойчив к тяжёлым нагрузкам.',
      price: 620,
      imageAsset: 'assets/products/differential.png',
      oemCode: 'OEM-41110-27',
      warrantyMonths: 12,
      stockCount: 9,
    ),
    Product(
      nameTk: 'Kardan mili',
      nameEn: 'Drive Shaft',
      nameRu: 'Карданный вал',
      descriptionTk:
          'Ýokary aýlaw tizliginde çydamly, deňagramlaşdyrylan kardan mili.',
      descriptionEn:
          'Precision-balanced drive shaft built to handle high rotational speeds without vibration.',
      descriptionRu:
          'Балансированный карданный вал, выдерживающий высокие обороты без вибраций.',
      price: 240,
      imageAsset: 'assets/products/driveshaft.png',
      oemCode: 'OEM-37100-19',
      warrantyMonths: 12,
      stockCount: 11,
    ),
    Product(
      nameTk: 'Debriýaž toplumy',
      nameEn: 'Clutch Kit',
      nameRu: 'Комплект сцепления',
      descriptionTk:
          'Disk, basyş plastinasy we podşipnigi öz içine alýan doly debriýaž toplumy.',
      descriptionEn:
          'Complete clutch kit including disc, pressure plate, and release bearing.',
      descriptionRu:
          'Полный комплект сцепления: диск, нажимной диск и выжимной подшипник.',
      price: 180,
      imageAsset: 'assets/products/clutch_kit.png',
      oemCode: 'OEM-31250-08',
      warrantyMonths: 12,
      stockCount: 14,
    ),
    Product(
      nameTk: 'Ön tampon',
      nameEn: 'Front Bumper',
      nameRu: 'Передний бампер',
      descriptionTk:
          'OEM ülňülerine laýyk gelýän, gönüden gurnalýan öň tampon.',
      descriptionEn:
          'Direct-fit front bumper matching OEM dimensions and mounting points.',
      descriptionRu:
          'Передний бампер прямой установки, полностью соответствует размерам оригинала.',
      price: 210,
      imageAsset: 'assets/products/front_bumper.png',
      oemCode: 'OEM-52119-06',
      warrantyMonths: 6,
      stockCount: 7,
    ),
    Product(
      nameTk: 'Panjur',
      nameEn: 'Radiator Grille',
      nameRu: 'Решётка радиатора',
      descriptionTk:
          'Awtoulagyň öňki keşbini dikeltmek üçin ýokary hilli plastik panjur.',
      descriptionEn:
          "High-quality plastic radiator grille to restore your vehicle's front-end appearance.",
      descriptionRu:
          'Качественная пластиковая решётка радиатора для восстановления внешнего вида авто.',
      price: 85,
      imageAsset: 'assets/products/grille.png',
      oemCode: 'OEM-53101-33',
      warrantyMonths: 6,
      stockCount: 13,
    ),
    Product(
      nameTk: 'Ön far',
      nameEn: 'Headlight',
      nameRu: 'Передняя фара',
      descriptionTk: 'Aýdyň ýagtylyk berýän, projektorly öň far toplumy.',
      descriptionEn:
          'Projector-style headlight assembly delivering clear, focused illumination.',
      descriptionRu:
          'Фара головного света проекторного типа с чётким направленным светом.',
      price: 165,
      imageAsset: 'assets/products/headlight.png',
      oemCode: 'OEM-81110-52',
      warrantyMonths: 12,
      stockCount: 8,
    ),
    Product(
      nameTk: 'Arka stop çyrasy',
      nameEn: 'Tail Light',
      nameRu: 'Задний фонарь',
      descriptionTk: 'LED signal ulgamly, suw geçirmeýän arka stop çyrasy.',
      descriptionEn:
          'Weatherproof tail light with integrated LED signal system.',
      descriptionRu:
          'Влагозащищённый задний фонарь со встроенной LED-сигнализацией.',
      price: 95,
      imageAsset: 'assets/products/tail_light.png',
      oemCode: 'OEM-81550-71',
      warrantyMonths: 12,
      stockCount: 10,
    ),
    Product(
      nameTk: 'Sis farsy',
      nameEn: 'Fog Light',
      nameRu: 'Противотуманная фара',
      descriptionTk:
          'Ýaramaz howa şertlerinde görnükliligi ýokarlandyrýan sis farsy.',
      descriptionEn:
          'Fog light designed to improve visibility in poor weather conditions.',
      descriptionRu:
          'Противотуманная фара для улучшения видимости в плохую погоду.',
      price: 45,
      imageAsset: 'assets/products/fog_light.png',
      oemCode: 'OEM-81210-14',
      warrantyMonths: 12,
      stockCount: 16,
    ),
    Product(
      nameTk: 'Ýan aýna',
      nameEn: 'Side Mirror',
      nameRu: 'Боковое зеркало',
      descriptionTk: 'Elektrik bilen sazlanýan, gyzdyryjyly ýan aýna.',
      descriptionEn:
          'Power-adjustable side mirror with integrated heating element.',
      descriptionRu: 'Боковое зеркало с электроприводом и функцией обогрева.',
      price: 70,
      imageAsset: 'assets/products/side_mirror.png',
      oemCode: 'OEM-87910-60',
      warrantyMonths: 12,
      stockCount: 12,
    ),
    Product(
      nameTk: 'Öň aýna',
      nameEn: 'Windshield',
      nameRu: 'Лобовое стекло',
      descriptionTk: 'UF şöhlelerinden goraýan gatlakly howpsuzlyk aýnasy.',
      descriptionEn: 'Laminated safety glass windshield with UV protection.',
      descriptionRu: 'Ламинированное лобовое стекло с защитой от УФ-излучения.',
      price: 190,
      imageAsset: 'assets/products/windshield.png',
      oemCode: 'OEM-56101-45',
      warrantyMonths: 6,
      stockCount: 5,
    ),
    Product(
      nameTk: 'Gösterge paneli',
      nameEn: 'Instrument Cluster',
      nameRu: 'Панель приборов',
      descriptionTk: 'Sanly displeýli, takyk görkezijili gösterge paneli.',
      descriptionEn:
          'Instrument cluster with digital display and precise gauge readings.',
      descriptionRu:
          'Панель приборов с цифровым дисплеем и точными показаниями.',
      price: 260,
      imageAsset: 'assets/products/instrument_cluster.png',
      oemCode: 'OEM-83800-27',
      warrantyMonths: 12,
      stockCount: 6,
    ),
    Product(
      nameTk: 'Dikiz aýnasy',
      nameEn: 'Rearview Mirror',
      nameRu: 'Зеркало заднего вида',
      descriptionTk: 'Awtomatiki garaňkylaşýan içerki dikiz aýnasy.',
      descriptionEn: 'Auto-dimming interior rearview mirror.',
      descriptionRu: 'Салонное зеркало заднего вида с автозатемнением.',
      price: 35,
      imageAsset: 'assets/products/rearview_mirror.png',
      oemCode: 'OEM-87810-02',
      warrantyMonths: 12,
      stockCount: 15,
    ),
    Product(
      nameTk: 'Rul',
      nameEn: 'Steering Wheel',
      nameRu: 'Руль',
      descriptionTk: 'Deri bilen örtülen, ergonomiki dizaýnly rul.',
      descriptionEn: 'Leather-wrapped steering wheel with ergonomic design.',
      descriptionRu: 'Руль в кожаной оплётке с эргономичным дизайном.',
      price: 150,
      imageAsset: 'assets/products/steering_wheel.png',
      oemCode: 'OEM-45100-89',
      warrantyMonths: 12,
      stockCount: 9,
    ),
    Product(
      nameTk: 'Öň oturgyç',
      nameEn: 'Front Seat',
      nameRu: 'Переднее сиденье',
      descriptionTk: 'Deri örtükli, ýylytma funksiýaly öň oturgyç.',
      descriptionEn: 'Leather-upholstered front seat with heating function.',
      descriptionRu: 'Переднее сиденье из кожи с функцией подогрева.',
      price: 340,
      imageAsset: 'assets/products/front_seat.png',
      oemCode: 'OEM-71100-73',
      warrantyMonths: 12,
      stockCount: 4,
    ),
    Product(
      nameTk: 'Merkezi konsol',
      nameEn: 'Center Console',
      nameRu: 'Центральная консоль',
      descriptionTk: 'Saklaýyş bölümli, stakan tutawaçly merkezi konsol.',
      descriptionEn: 'Center console with storage compartment and cup holders.',
      descriptionRu:
          'Центральная консоль с отсеком для хранения и подстаканниками.',
      price: 120,
      imageAsset: 'assets/products/center_console.png',
      oemCode: 'OEM-58910-17',
      warrantyMonths: 6,
      stockCount: 10,
    ),
    Product(
      nameTk: 'Motor ýagy',
      nameEn: 'Engine Oil',
      nameRu: 'Моторное масло',
      descriptionTk:
          'Benzinli we dizel hereketlendirijileri üçin doly sintetiki motor ýagy, ýokary temperaturada durnukly we uzak wagtlap goragy üpjün edýär.',
      descriptionEn:
          'Fully synthetic engine oil formulated for modern engines, stable under high temperatures and built for long-lasting protection.',
      descriptionRu:
          'Полностью синтетическое моторное масло для современных двигателей, стабильное при высоких температурах и обеспечивающее долгую защиту.',
      price: 45,
      imageAsset: 'assets/products/engine_oil.jpg',
      oemCode: 'OEM-08880-01',
      warrantyMonths: 6,
      stockCount: 32,
    ),
    Product(
      nameTk: 'Ýag süzgüji',
      nameEn: 'Oil Filter',
      nameRu: 'Масляный фильтр',
      descriptionTk:
          'OEM ülňülerine laýyk gelýän ýag süzgüji, hereketlendirijini hapalanmadan goraýar.',
      descriptionEn:
          'OEM-spec oil filter that keeps contaminants out of the engine for cleaner, longer-lasting lubrication.',
      descriptionRu:
          'Масляный фильтр по стандартам OEM, защищающий двигатель от загрязнений.',
      price: 18,
      imageAsset: 'assets/products/oil_filter.jpg',
      oemCode: 'OEM-90915-20',
      warrantyMonths: 6,
      stockCount: 40,
    ),
    Product(
      nameTk: 'Salon süzgüji',
      nameEn: 'Cabin Air Filter',
      nameRu: 'Салонный фильтр',
      descriptionTk:
          'Tozy we allergenleri saklaýan, sazlaşykly howa akymyny üpjün edýän salon süzgüji.',
      descriptionEn:
          'Cabin air filter that traps dust and allergens for cleaner airflow inside the vehicle.',
      descriptionRu:
          'Салонный фильтр, задерживающий пыль и аллергены для более чистого воздуха в салоне.',
      price: 22,
      imageAsset: 'assets/products/cabin_filter.jpg',
      oemCode: 'OEM-87139-06',
      warrantyMonths: 6,
      stockCount: 27,
    ),
    Product(
      nameTk: 'Akkumulýator',
      nameEn: 'Car Battery',
      nameRu: 'Аккумулятор',
      descriptionTk:
          'Ygtybarly başlangyç güýji we uzak ömri üpjün edýän, tehniki hyzmat talap etmeýän akkumulýator.',
      descriptionEn:
          'Maintenance-free car battery delivering reliable starting power and a long service life.',
      descriptionRu:
          'Необслуживаемый аккумулятор с надёжным пусковым током и долгим сроком службы.',
      price: 140,
      imageAsset: 'assets/products/car_battery.jpg',
      oemCode: 'OEM-28800-54',
      warrantyMonths: 18,
      stockCount: 15,
    ),
    Product(
      nameTk: 'Içki arassalaýjy spreý',
      nameEn: 'Interior Cleaner Spray',
      nameRu: 'Спрей для чистки салона',
      descriptionTk:
          'Salonyň üstlerini arassalaýan we täzeden janlandyrýan, ýokary täsirli arassalaýjy spreý.',
      descriptionEn:
          'High-performance cleaning spray that refreshes and revives interior surfaces.',
      descriptionRu:
          'Эффективный чистящий спрей, освежающий и восстанавливающий поверхности салона.',
      price: 12,
      imageAsset: 'assets/products/interior_cleaner.jpg',
      oemCode: 'OEM-08630-11',
      warrantyMonths: 3,
      stockCount: 50,
    ),
  ];

  static final List<Order> orders = [
    Order(
      productNameTk: 'Debriýaž toplumy',
      productNameEn: 'Clutch Kit',
      productNameRu: 'Комплект сцепления',
      date: DateTime.now().subtract(const Duration(days: 6)),
      price: 180,
      statusTk: 'Gowşuryldy',
      statusEn: 'Delivered',
      statusRu: 'Доставлено',
      imageAsset: 'assets/products/clutch_kit.png',
    ),
    Order(
      productNameTk: 'Ön far',
      productNameEn: 'Headlight',
      productNameRu: 'Передняя фара',
      date: DateTime.now().subtract(const Duration(days: 34)),
      price: 165,
      statusTk: 'Gowşuryldy',
      statusEn: 'Delivered',
      statusRu: 'Доставлено',
      imageAsset: 'assets/products/headlight.png',
    ),
    Order(
      productNameTk: 'Gösterge paneli',
      productNameEn: 'Instrument Cluster',
      productNameRu: 'Панель приборов',
      date: DateTime.now().subtract(const Duration(days: 1)),
      price: 260,
      statusTk: 'Ýolda',
      statusEn: 'In Transit',
      statusRu: 'В пути',
      imageAsset: 'assets/products/instrument_cluster.png',
    ),
  ];

  static final List<NewCarListing> newCarListings = [
    NewCarListing(
      id: 'solstice_apex_rs',
      nameTk: 'Solstice Apex RS',
      nameEn: 'Solstice Apex RS',
      nameRu: 'Solstice Apex RS',
      basePrice: 140000,
      modelAsset: '',
      paintMaterialName: 'body_paint',
      engineTk: '3.0L Twin-Turbo',
      engineEn: '3.0L Twin-Turbo',
      engineRu: '3.0L Twin-Turbo',
      fuelConsumption: 9.6,
      bodyType: 'coupe',
      trunkCapacityLiters: 440,
      trims: [
        TrimLevel(
          nameTk: 'Competition',
          nameEn: 'Competition',
          nameRu: 'Competition',
          priceDelta: 0,
          featuresTk: ['510 at güýji', 'Sport oturgyçlar'],
          featuresEn: ['510 hp', 'Sport bucket seats'],
          featuresRu: ['510 л.с.', 'Спортивные ковши'],
        ),
        TrimLevel(
          nameTk: 'RS Track',
          nameEn: 'RS Track',
          nameRu: 'RS Track',
          priceDelta: 25000,
          featuresTk: ['550 at güýji', '100 kg ýeňil', 'Track paket'],
          featuresEn: ['550 hp', '100 kg lighter', 'Track package'],
          featuresRu: ['550 л.с.', 'На 100 кг легче', 'Трек-пакет'],
        ),
      ],
    ),
    NewCarListing(
      id: 'solstice_voyager_xl',
      nameTk: 'Solstice Voyager XL',
      nameEn: 'Solstice Voyager XL',
      nameRu: 'Solstice Voyager XL',
      basePrice: 145000,
      modelAsset: '',
      paintMaterialName: 'body_paint',
      engineTk: '4.4L V8 BiTurbo',
      engineEn: '4.4L V8 BiTurbo',
      engineRu: '4.4L V8 BiTurbo',
      fuelConsumption: 12.4,
      bodyType: 'suv',
      trunkCapacityLiters: 750,
      trims: [
        TrimLevel(
          nameTk: 'Standard',
          nameEn: 'Standard',
          nameRu: 'Standard',
          priceDelta: 0,
          featuresTk: ['630 at güýji', '7 orunlyk salon', '23" tigirler'],
          featuresEn: ['630 hp', '7-seat cabin', '23" wheels'],
          featuresRu: ['630 л.с.', 'Салон на 7 мест', 'Диски 23"'],
        ),
        TrimLevel(
          nameTk: 'Exclusive',
          nameEn: 'Exclusive',
          nameRu: 'Exclusive',
          priceDelta: 18000,
          featuresTk: ['Premium deri', 'Premium ses ulgamy', 'Sky Lounge üçek'],
          featuresEn: [
            'Premium leather',
            'Premium sound system',
            'Sky Lounge roof',
          ],
          featuresRu: [
            'Кожа Premium',
            'Аудиосистема Premium',
            'Крыша Sky Lounge',
          ],
        ),
      ],
    ),
    NewCarListing(
      id: 'solstice_summit_gt',
      nameTk: 'Solstice Summit GT',
      nameEn: 'Solstice Summit GT',
      nameRu: 'Solstice Summit GT',
      basePrice: 125000,
      modelAsset: '',
      paintMaterialName: 'body_paint',
      engineTk: '4.4L V8 Twin-Turbo',
      engineEn: '4.4L V8 Twin-Turbo',
      engineRu: '4.4L V8 Twin-Turbo',
      fuelConsumption: 13.0,
      bodyType: 'suv',
      trunkCapacityLiters: 580,
      trims: [
        TrimLevel(
          nameTk: 'Competition',
          nameEn: 'Competition',
          nameRu: 'Competition',
          priceDelta: 0,
          featuresTk: ['625 at güýji', 'Sport diferensial'],
          featuresEn: ['625 hp', 'Sport differential'],
          featuresRu: ['625 л.с.', 'Спортивный дифференциал'],
        ),
        TrimLevel(
          nameTk: 'GT Carbon',
          nameEn: 'GT Carbon',
          nameRu: 'GT Carbon',
          priceDelta: 12000,
          featuresTk: ['Karbon bezeg toplumy', 'Karbon-keramiki tormozlar'],
          featuresEn: ['Carbon exterior package', 'Carbon-ceramic brakes'],
          featuresRu: ['Карбоновый пакет', 'Карбон-керамические тормоза'],
        ),
      ],
    ),
  ];

  static final List<Campaign> campaigns = [
    const Campaign(
      titleTk: 'Motor ýagyna %20 arzanladyş',
      titleEn: '20% off engine oil change',
      titleRu: 'Скидка 20% на замену масла',
      bodyTk:
          'Şu aý motor ýagyňyzy çalyşdyranyňyzda %20 arzanladyşdan peýdalanyň.',
      bodyEn: 'Change your engine oil this month and enjoy a 20% discount.',
      bodyRu: 'Замените моторное масло в этом месяце и получите скидку 20%.',
      icon: HugeIcons.strokeRoundedOilBarrel,
      gradient: [AppColors.primaryBlue, AppColors.primaryBlueDark],
      linkedProductOemCode: 'OEM-08880-01',
    ),
    const Campaign(
      titleTk: '10,000 km çenli mugt hyzmat',
      titleEn: 'Free maintenance up to 10,000 km',
      titleRu: 'Бесплатное ТО до 10 000 км',
      bodyTk:
          'Täze awtoulag alanlar üçin ilkinji 10,000 km çenli tehniki hyzmat mugt.',
      bodyEn:
          'New vehicle owners get free maintenance up to their first 10,000 km.',
      bodyRu: 'Для новых владельцев бесплатное ТО до первых 10 000 км.',
      icon: HugeIcons.strokeRoundedWrench01,
      gradient: [AppColors.black, AppColors.charcoal],
    ),
    const Campaign(
      titleTk: 'Solstice Apex RS synag sürüşi hepdesi',
      titleEn: 'Solstice Apex RS test drive week',
      titleRu: 'Неделя тест-драйва Solstice Apex RS',
      bodyTk:
          'Bu hepde islendik dilerde Solstice Apex RS-i mugt synag sürüşinde synaň.',
      bodyEn:
          'Test drive the Solstice Apex RS for free at any dealership this week.',
      bodyRu:
          'На этой неделе бесплатный тест-драйв Solstice Apex RS в любом дилерском центре.',
      icon: HugeIcons.strokeRoundedSteering,
      gradient: [AppColors.success, AppColors.primaryBlueDark],
    ),
  ];

  /// Mock trade-in valuation: looks up a base price from [newCarListings] by
  /// matching model name (falls back to a flat estimate for free-text
  /// entries), then applies age/mileage/condition depreciation.
  static double estimateTradeInValue({
    required String model,
    required int year,
    required int mileageKm,
    required String condition,
  }) {
    double basePrice = 20000;
    for (final listing in newCarListings) {
      if (listing.nameTk.toLowerCase().contains(model.toLowerCase()) ||
          model.toLowerCase().contains(listing.nameTk.toLowerCase())) {
        basePrice = listing.basePrice;
        break;
      }
    }
    final yearsOld = (DateTime.now().year - year).clamp(0, 30);
    double value = basePrice * (1 - 0.08 * yearsOld).clamp(0.35, 1.0);
    value -= (mileageKm / 10000) * 300;
    const conditionMultiplier = {'excellent': 1.0, 'good': 0.92, 'fair': 0.8};
    value *= conditionMultiplier[condition] ?? 0.85;
    return value.clamp(500, basePrice);
  }

  static final List<ServiceHistoryRecord> serviceHistory = [
    ServiceHistoryRecord(
      vehicle: sprint340,
      date: DateTime.now().subtract(const Duration(days: 20)),
      mileageKm: 60800,
      descriptionTk: 'Tehniki hyzmat + ýag çalyşmak',
      descriptionEn: 'Maintenance service + oil change',
      descriptionRu: 'ТО + замена масла',
      cost: 145,
      dealerName: 'CarCare Aşgabat',
    ),
    ServiceHistoryRecord(
      vehicle: sprint340,
      date: DateTime.now().subtract(const Duration(days: 210)),
      mileageKm: 48200,
      descriptionTk: 'Tormoz kolodkalaryny çalyşmak',
      descriptionEn: 'Brake pad replacement',
      descriptionRu: 'Замена тормозных колодок',
      cost: 210,
      dealerName: 'CarCare Aşgabat',
    ),
    ServiceHistoryRecord(
      vehicle: apexRs,
      date: DateTime.now().subtract(const Duration(days: 45)),
      mileageKm: 15200,
      descriptionTk: 'Ilkinji 15,000 km barlagy',
      descriptionEn: 'First 15,000 km inspection',
      descriptionRu: 'Первый осмотр на 15 000 км',
      cost: 0,
      dealerName: 'CarCare Aşgabat',
    ),
  ];

  static final List<MonthlyExpense> monthlyExpenses = [
    MonthlyExpense(
      month: DateTime(DateTime.now().year, DateTime.now().month - 5),
      fuelCost: 210,
      serviceCost: 0,
      partsCost: 40,
    ),
    MonthlyExpense(
      month: DateTime(DateTime.now().year, DateTime.now().month - 4),
      fuelCost: 195,
      serviceCost: 145,
      partsCost: 0,
    ),
    MonthlyExpense(
      month: DateTime(DateTime.now().year, DateTime.now().month - 3),
      fuelCost: 225,
      serviceCost: 0,
      partsCost: 60,
    ),
    MonthlyExpense(
      month: DateTime(DateTime.now().year, DateTime.now().month - 2),
      fuelCost: 200,
      serviceCost: 210,
      partsCost: 0,
    ),
    MonthlyExpense(
      month: DateTime(DateTime.now().year, DateTime.now().month - 1),
      fuelCost: 230,
      serviceCost: 0,
      partsCost: 25,
    ),
    MonthlyExpense(
      month: DateTime(DateTime.now().year, DateTime.now().month),
      fuelCost: 195,
      serviceCost: 0,
      partsCost: 29,
    ),
  ];

  static final List<LoyaltyTransaction> seedLoyaltyTransactions = [
    LoyaltyTransaction(
      descriptionTk: 'Tehniki hyzmat üçin baýrak',
      descriptionEn: 'Service visit reward',
      descriptionRu: 'Награда за визит на ТО',
      points: 300,
      date: DateTime.now().subtract(const Duration(days: 12)),
      icon: HugeIcons.strokeRoundedWrench01,
    ),
    LoyaltyTransaction(
      descriptionTk: 'Ätiýaçlyk şaý satyn alnyşy',
      descriptionEn: 'Spare part purchase',
      descriptionRu: 'Покупка запчасти',
      points: 120,
      date: DateTime.now().subtract(const Duration(days: 34)),
      icon: HugeIcons.strokeRoundedShoppingCart01,
    ),
    LoyaltyTransaction(
      descriptionTk: 'Hoş geldiňiz baýragy',
      descriptionEn: 'Welcome bonus',
      descriptionRu: 'Приветственный бонус',
      points: 830,
      date: DateTime.now().subtract(const Duration(days: 96)),
      icon: HugeIcons.strokeRoundedGift,
    ),
  ];

  static final List<AppNotification> notifications = [
    AppNotification(
      titleTk: 'Hyzmat wagty ýakynlaşýar',
      titleEn: 'Service due soon',
      titleRu: 'Скоро ТО',
      bodyTk: 'Solstice Apex RS ulagyňyz 15,000 km-de tehniki hyzmata mätäç',
      bodyEn: 'Your Solstice Apex RS needs maintenance at 15,000 km',
      bodyRu: 'Вашему Solstice Apex RS требуется ТО на 15 000 км',
      icon: HugeIcons.strokeRoundedWrench01,
      time: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    AppNotification(
      titleTk: 'Täze kampaniýa',
      titleEn: 'New campaign',
      titleRu: 'Новая акция',
      bodyTk: 'Tomus kepillik kampaniýasy başlady',
      bodyEn: 'Summer warranty campaign has started',
      bodyRu: 'Началась летняя гарантийная акция',
      icon: HugeIcons.strokeRoundedTag02,
      time: DateTime.now().subtract(const Duration(hours: 8)),
      read: true,
    ),
    AppNotification(
      titleTk: 'Sargydyňyz ýolda',
      titleEn: 'Your order is on the way',
      titleRu: 'Ваш заказ в пути',
      bodyTk: 'Kamera ulgamy sargydyňyz eltilýär',
      bodyEn: 'Your Dash Camera Kit order is being delivered',
      bodyRu: 'Ваш заказ комплекта видеорегистратора доставляется',
      icon: HugeIcons.strokeRoundedTruckDelivery,
      time: DateTime.now().subtract(const Duration(days: 1)),
      read: true,
    ),
    AppNotification(
      titleTk: 'Programma üpjünçiligi täzelendi',
      titleEn: 'Software update available',
      titleRu: 'Доступно обновление ПО',
      bodyTk: 'ECU programma üpjünçiligi täze wersiýa çykdy',
      bodyEn: 'A new ECU software version is available',
      bodyRu: 'Доступна новая версия ПО ЭБУ',
      icon: HugeIcons.strokeRoundedCloudUpload,
      time: DateTime.now().subtract(const Duration(days: 3)),
      read: true,
    ),
  ];
}
