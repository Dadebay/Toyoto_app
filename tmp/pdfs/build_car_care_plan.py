from pathlib import Path
from math import ceil
from xml.sax.saxutils import escape

from reportlab.pdfgen import canvas
from reportlab.lib import colors
from reportlab.lib.enums import TA_LEFT
from reportlab.lib.styles import ParagraphStyle
from reportlab.platypus import Paragraph, Table, TableStyle
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont

ROOT = Path('/Users/dadebay/Developer/apps/projects/car_care')
OUT = ROOT / 'output/pdf/Gurbanow_Dadebay_Car_Care_ESP_Business_Plan.pdf'
OUT.parent.mkdir(parents=True, exist_ok=True)
FONT_DIR = ROOT / 'toyota_app/assets/fonts'
for name, filename in [('Body', 'Gilroy-Regular.ttf'), ('BodyBold', 'Gilroy-Bold.ttf'),
                       ('Display', 'Gilroy-SemiBold.ttf')]:
    pdfmetrics.registerFont(TTFont(name, str(FONT_DIR / filename)))
pdfmetrics.registerFontFamily('Body', normal='Body', bold='BodyBold', italic='Body', boldItalic='BodyBold')

W, H = 595.276, 841.89
LEFT, RIGHT = 48, 48
WIDTH = W - LEFT - RIGHT
INK = colors.HexColor('#241D38')
ACCENT = colors.HexColor('#7541A6')
MUTED = colors.HexColor('#6A6377')
LINE = colors.HexColor('#E3DEEC')
LIGHT = colors.HexColor('#F5F1FA')
WHITE = colors.white
STYLES = {
    'body': ParagraphStyle('body', fontName='Body', fontSize=10.3, leading=15, textColor=INK, spaceAfter=0),
    'small': ParagraphStyle('small', fontName='Body', fontSize=8.6, leading=12, textColor=MUTED),
    'table': ParagraphStyle('table', fontName='Body', fontSize=9.3, leading=13, textColor=INK),
    'table_small': ParagraphStyle('table_small', fontName='Body', fontSize=8.8, leading=12, textColor=INK),
    'th': ParagraphStyle('th', fontName='BodyBold', fontSize=9, leading=12, textColor=WHITE),
    'section': ParagraphStyle('section', fontName='BodyBold', fontSize=15.5, leading=20, textColor=INK),
    'callout': ParagraphStyle('callout', fontName='Display', fontSize=15, leading=21, textColor=INK),
}
c = canvas.Canvas(str(OUT), pagesize=(W, H))
c.setTitle('Car Care Project - ESP Business Plan')
c.setAuthor('Gurbanow Dadebay')
c.setSubject('English for Specific Purposes project; survey-based business plan for CarCare')
c.setCreator('Car Care Project')
PAGE = 0
bottoms = []

def para(text, y, style='body', x=LEFT, width=WIDTH, gap=10):
    p = Paragraph(text, STYLES[style])
    _, h = p.wrap(width, H)
    p.drawOn(c, x, y-h)
    return y-h-gap

def section(title, y):
    return para(title, y, 'section', gap=9)

def note(text, y, gap=10):
    return para(text, y, 'small', gap=gap)

def bullet(title, text, y):
    c.setFillColor(ACCENT)
    c.circle(LEFT+3, y-6, 2, fill=1, stroke=0)
    return para(f'<b>{title}</b> {text}', y, x=LEFT+14, width=WIDTH-14, gap=8)

def box(text, y, style='body', fill=LIGHT, pad=14, gap=14):
    p = Paragraph(text, STYLES[style])
    _, ph = p.wrap(WIDTH-2*pad, H)
    bh = ph+2*pad
    c.setFillColor(fill)
    c.roundRect(LEFT, y-bh, WIDTH, bh, 7, fill=1, stroke=0)
    c.setFillColor(ACCENT)
    c.rect(LEFT, y-bh, 3, bh, fill=1, stroke=0)
    p.drawOn(c, LEFT+pad, y-pad-ph)
    return y-bh-gap

def table(headers, rows, widths, y, small=False, aligns=None, total_rows=(), padding=7):
    style = 'table_small' if small else 'table'
    data = [[Paragraph(escape(str(x)), STYLES['th']) for x in headers]]
    data += [[Paragraph(str(x), STYLES[style]) for x in row] for row in rows]
    t = Table(data, colWidths=widths, hAlign='LEFT')
    specs = [
        ('BACKGROUND', (0,0), (-1,0), INK),
        ('VALIGN', (0,0), (-1,-1), 'TOP'),
        ('LEFTPADDING', (0,0), (-1,-1), 10),
        ('RIGHTPADDING', (0,0), (-1,-1), 10),
        ('TOPPADDING', (0,0), (-1,-1), padding),
        ('BOTTOMPADDING', (0,0), (-1,-1), padding),
        ('LINEBELOW', (0,0), (-1,0), 0.5, INK),
    ]
    for i in range(1,len(data)):
        specs.append(('BACKGROUND', (0,i), (-1,i), WHITE if i%2==0 else colors.HexColor('#F7F5FA')))
        specs.append(('LINEBELOW', (0,i), (-1,i), 0.35, LINE))
    for i in total_rows:
        specs.append(('BACKGROUND', (0,i), (-1,i), colors.HexColor('#EBE2F7')))
    if aligns:
        for col, align in aligns.items():
            specs.append(('ALIGN', (col,1), (col,-1), align))
            # Paragraph alignment is controlled separately from Table alignment.
            for row in data[1:]:
                row[col].style = ParagraphStyle(f'align_{col}_{len(specs)}', parent=row[col].style, alignment=align)
    t.setStyle(TableStyle(specs))
    _, th = t.wrap(WIDTH, H)
    t.drawOn(c, LEFT, y-th)
    return y-th-14

def new_page(title, subtitle=None):
    global PAGE
    PAGE += 1
    c.setFillColor(ACCENT)
    c.rect(0, H-9, W, 9, fill=1, stroke=0)
    c.setFont('BodyBold', 9)
    c.setFillColor(ACCENT)
    c.drawString(LEFT, H-38, 'CARCARE  /  ESP BUSINESS PLAN')
    c.setFont('Body', 8.4)
    c.setFillColor(MUTED)
    c.drawRightString(W-RIGHT, H-38, 'GURBANOW DADEBAY')
    y = H-75
    c.setFont('Display', 27)
    c.setFillColor(INK)
    c.drawString(LEFT, y, title)
    y -= 18
    if subtitle:
        y = note(subtitle, y, gap=13)
    else:
        y -= 12
    return y

def finish(y):
    assert y >= 64, f'Page {PAGE} content overlaps footer: {y}'
    bottoms.append(round(y,1))
    c.setStrokeColor(LINE)
    c.setLineWidth(0.7)
    c.line(LEFT, 48, W-RIGHT, 48)
    c.setFillColor(MUTED)
    c.setFont('Body', 8)
    c.drawString(LEFT, 32, 'Car Care Project  |  30 November 2026')
    c.drawRightString(W-RIGHT, 32, f'{PAGE} / 6')
    c.showPage()

# 1. Cover information and the three-sentence executive summary.
y = new_page('Car Care Project', 'English for Specific Purposes (ESP)  |  Business Plan')
c.setFont('BodyBold', 12)
c.setFillColor(INK)
c.drawString(LEFT, y-7, 'Gurbanow Dadebay')
y -= 29
y = box('One place for smarter vehicle care.', y, 'callout')
y = section('Executive Summary', y)
y = para('CarCare combines vehicle care with an Exclusive plan for remote start and 360-degree exterior viewing. Entry subscriptions start at $5 per month or $50 per year. Revenues are expected to grow from $5,600 in Year 1 to $25,200 in Year 3 for entry subscriptions, based on assumed subscriber growth.', y, gap=17)
y = section('Business Description', y)
y = para('CarCare will help vehicle owners record fuel purchases, repairs, and maintenance history in one app. A service directory will help users find local repair centres and compare the information those businesses provide. Customers will choose an entry subscription or the Exclusive plan with connected vehicle equipment.', y)
y = para('The initial market is Ashgabat: 14 of the 20 survey responses named Ashgabat or an Ashgabat location. The entry plan will cost $5 per month or $50 per year. Exclusive pricing will be set after adding the costs of the device, cameras, installation, and SIM/data service.', y, gap=16)
y = section('Exclusive: Connected Vehicle Control', y)
y = para('Exclusive will use a device installed in the vehicle, with its own SIM card and phone number. Its mobile data connection will send vehicle information and video from connected exterior cameras to the owner\'s phone.', y)
y = para('The owner will be able to start a compatible parked vehicle remotely and open a live 360-degree view around the car. Suitable low-light cameras will support checking the vehicle\'s surroundings after dark. The phone app will replace a separate remote control for these supported functions.', y, gap=16)
y = section('Target Customers', y)
y = para('The target group is vehicle owners and regular drivers who want organised records and service information. Exclusive is aimed at owners who also want phone-based remote control and the ability to check their parked vehicle\'s surroundings, including at night.', y)
finish(y)

# 2. Product and delivery.
y = new_page('Product & Operations', 'Vehicle-care app subscriptions and the Exclusive connected-device plan.')
y = section('The Proposed Service', y)
y = table(['Feature', 'Customer benefit and planned scope'], [
    ['Maintenance reminders', 'Reminders based on dates or mileage entered by the user.'],
    ['Fuel and expense tracking', 'A simple log of fuel, repairs, and other vehicle expenses.'],
    ['Digital service history', 'A dated record of work carried out and receipts added by the user.'],
    ['Local service directory', 'Service-centre profiles, contact details, and clearly described prices where provided.'],
    ['Subscription reports', 'Detailed spending summaries, exports, and optional AI-assisted explanations.'],
    ['Exclusive connected features', 'Installed SIM-connected device for remote start and 360-degree exterior camera viewing.'],
], [145, WIDTH-145], y)
y = note('Voice entry, spare-part listings, and roadside assistance are possible later additions.', y, gap=15)
y = section('How the App Will Work', y)
y = para('<b>1. Add a vehicle:</b> enter its profile and mileage. <b>2. Keep records:</b> log fuel, repairs, and maintenance. <b>3. Plan ahead:</b> check reminders and service history. <b>4. Review or find help:</b> view spending or a local service-centre profile.', y)
y -= 5
y = section('Management and Daily Operations', y)
y = para('The founder will manage development, support, marketing, and directory information. Independent service providers will carry out repairs, while qualified installers will fit compatible Exclusive devices and cameras.', y)
y = para('Daily work will include answering support requests, checking backups, and keeping service details correct. Owners will control access to their vehicle information and live camera views.', y, gap=15)
y = section('Launch Schedule', y)
y = table(['Period', 'Planned activity'], [
    ['Months 1-2', 'Build and test the app and its connection to the Exclusive device.'],
    ['Month 3', 'Check device compatibility, remote start, and 360-degree camera views.'],
    ['Months 4-6', 'Improve the app and set Exclusive prices after hardware and data-cost checks.'],
], [95, WIDTH-95], y, small=True)
finish(y)

# 3. Actual Google Forms aggregates, observed on 30 November 2026.
y = new_page('Market Research', 'CarCare - Vehicle Care Survey  |  Snapshot: 30 November 2026')
card_gap = 10
card_w = (WIDTH-2*card_gap)/3
for i,(value,label) in enumerate([
    ('20', 'total survey responses'),
    ('16 / 19', 'want one-app expense tracking'),
    ('6 / 19', 'would consider Premium: Yes'),
]):
    x = LEFT+i*(card_w+card_gap)
    c.setFillColor(LIGHT)
    c.roundRect(x, y-70, card_w, 70, 6, fill=1, stroke=0)
    c.setFillColor(ACCENT)
    c.setFont('BodyBold', 23)
    c.drawString(x+12,y-29,value)
    para(label, y-40, 'small', x=x+12, width=card_w-24, gap=0)
y -= 89
y = section('Most Requested Features', y)
y = note('Question 7: 18 responses; respondents could select several options. Top five options shown.', y, gap=8)
for label,count in [('Nearby trusted service centres',9),('Fuel and expense tracking',8),
                    ('Maintenance reminders',8),('Digital service history',7),('Spare-part catalogue',6)]:
    c.setFont('Body',9.3)
    c.setFillColor(INK)
    c.drawString(LEFT,y-10,label)
    bx = LEFT+203
    bw = 190
    c.setFillColor(LINE)
    c.roundRect(bx,y-12,bw,9,3,fill=1,stroke=0)
    c.setFillColor(ACCENT)
    c.roundRect(bx,y-12,bw*count/18,9,3,fill=1,stroke=0)
    c.setFont('BodyBold',9.2)
    c.drawRightString(W-RIGHT,y-10,f'{count}/18 ({100*count/18:.1f}%)')
    y -= 25
y -= 9
y = section('Local Market Problem and Opportunity', y)
y = para('According to the project owner\'s local observations, Magicar-style car alarms are commonly used in Turkmenistan. Traditional fob-based setups require a separate remote, which adds cost and can be lost or broken if dropped. Alarm notifications can warn an owner about a problem, but without connected cameras the owner cannot see what is happening around a distant vehicle.', y)
y = para('CarCare\'s Exclusive plan aims to address these problems through phone-based control, notifications, and live 360-degree exterior viewing. An installed SIM-connected device and compatible cameras will let owners start a parked vehicle remotely and check its surroundings after an alert, including at night with suitable cameras and mobile coverage. Exclusive will still require equipment, installation, and mobile-data costs.', y)
y = section('Research Limits and Next Step', y)
y = para('This small, self-selected sample does not establish demand across the whole city. Only 10/20 respondents currently owned or regularly used a vehicle; seven planned to buy one and three answered "No". Question totals range from 17 to 20 for the closed questions because some were skipped. The next step is to test the app and price with actual vehicle owners.', y, gap=9)
finish(y)

# 4. Marketing, alternative solutions, persuasive English.
y = new_page('Marketing Strategy', 'A practical offer based on the problems raised in the survey.')
y = section('Marketing Mix: The Four Ps', y)
y = table(['Element', 'Proposed approach'], [
    ['Product', 'Vehicle records and service information, plus Exclusive remote start and 360-degree exterior viewing.'],
    ['Price', 'Entry plan: $5/month or $50/year. Exclusive pricing will add device, camera, installation, and SIM/data costs; amounts are not yet set.'],
    ['Place', 'An initial digital pilot in Ashgabat, with online registration and invitations through local vehicle-owner communities.'],
    ['Promotion', 'Short feature demonstrations, social-media posts, referrals, and QR-code invitations at participating service centres.'],
], [80, WIDTH-80], y)
y = section('Competitive Analysis', y)
y = para('CarCare aims to bring these functions together in a single phone app.', y)
y = table(['Current approach', 'Why people use it', 'CarCare\'s planned advantage'], [
    ['Notes and receipts', 'Simple and familiar.', 'Link records to reminders and reports.'],
    ['Separate remote fob', 'Quick access to remote commands.', 'Use a phone for supported commands and add exterior camera viewing.'],
    ['Service centres', 'Repair expertise and personal contact.', 'Keep records from several providers in one place.'],
], [118, 148, WIDTH-266], y, small=True)
y = section('Customer Message', y)
y = box('Keep your vehicle history and connected controls in one app. CarCare brings spending records and local service information to your phone. With Exclusive, you can start a compatible parked car remotely and check its surroundings in 360 degrees, including after dark with suitable cameras. Entry subscriptions start at $5 per month or $50 per year.', y)
y = section('How Success Will Be Measured', y)
y = para('CarCare will track registrations, repeat use after 30 days, and paid subscriptions. Exclusive testing will check connection reliability, remote commands, and camera coverage. Customer feedback will guide improvements and help set the final equipment and service prices.', y)
finish(y)

# 5. Explicit hypothetical budget.
y = new_page('Financial Plan', 'App operations and initial equipment  |  Illustrative figures in USD')
y = note('The figures below are planning assumptions, not supplier quotes or actual business results. USD is used for comparison in this course project; local pricing and payment arrangements still need testing.', y, gap=15)
y = section('Start-up Costs', y)
startup = [('Device purchase',250),('Device testing',200),
           ('Domain and launch materials',50),('Advertising budget',200),('Launch contingency',150)]
startup_total = sum(v for _,v in startup)
assert startup_total == 850
y = table(['One-time item', 'Budget'],
          [[name, f'${value:,}'] for name,value in startup]+[['<b>Total start-up budget</b>',f'<b>${startup_total:,}</b>']],
          [WIDTH-110,110], y, total_rows=(6,), padding=4.5)
y = section('Annual Fixed Operating Costs', y)
fixed = [('Hosting and storage',600,900,1200),('AI and reporting tools',300,450,600),
         ('Software and platform allowance',200,200,200),('Marketing',600,900,1200),
         ('Support and administration',1000,1000,1400)]
fixed_totals = [sum(row[i] for row in fixed) for i in (1,2,3)]
assert fixed_totals == [2700,3450,4600]
y = table(['Cost category','Year 1','Year 2','Year 3'],
          [[row[0]]+[f'${v:,}' for v in row[1:]] for row in fixed]+
          [['<b>Total fixed costs</b>']+[f'<b>${v:,}</b>' for v in fixed_totals]],
          [WIDTH-216,72,72,72], y, small=True, total_rows=(6,), padding=4.5)
y = section('Subscription Plans and Forecast Basis', y)
y = bullet('Entry plan:', '$5 per month or $50 per year. Annual billing saves $10 against twelve monthly payments.', y)
y = bullet('Paid accounts:', 'assumed annual averages of 100, 250, and 450 in Years 1-3. These are planning assumptions, not survey-based sales estimates.', y)
y = bullet('Plan mix:', '60% monthly and 40% annual, assumed for this forecast. This gives $56 in annual revenue per average paid account.', y)
y = bullet('Costs:', 'a 5% payment fee is assumed. Development is founder-led; founder pay, taxes, and financing costs are excluded.', y)
y = note('Initial device purchase and testing are included above. Exclusive sales, customer equipment and installations, SIM/data, and video-service costs are not modelled. The survey did not test the $50 annual offer.', y)
finish(y)

# 6. Mathematically consistent result, break-even, downside, sources.
y = new_page('Three-Year Projections', 'Entry subscriptions and start-up equipment  |  No Exclusive sales assumed.')
paid = [100,250,450]
monthly_price, annual_price = 5, 50
monthly_accounts = [n*60//100 for n in paid]
annual_accounts = [n-monthly for n,monthly in zip(paid,monthly_accounts)]
revenues = [m*monthly_price*12+a*annual_price for m,a in zip(monthly_accounts,annual_accounts)]
fees = [int(v*0.05) for v in revenues]
startups = [startup_total,0,0]
costs = [fixed_totals[i]+fees[i]+startups[i] for i in range(3)]
profits = [revenues[i]-costs[i] for i in range(3)]
cumulative = [sum(profits[:i+1]) for i in range(3)]
assert monthly_accounts == [60,150,270]
assert annual_accounts == [40,100,180]
assert revenues == [5600,14000,25200]
assert costs == [3830,4150,5860]
assert profits == [1770,9850,19340]
assert cumulative == [1770,11620,30960]
def money(v):
    return f'-${abs(v):,}' if v < 0 else f'${v:,}'
rows = [
    ['Average paid accounts']+[str(v) for v in paid],
    ['Entry subscription revenue']+[money(v) for v in revenues],
    ['Fixed operating costs']+[money(v) for v in fixed_totals],
    ['Payment fees (5%)']+[money(v) for v in fees],
    ['One-time start-up costs']+[money(v) for v in startups],
    ['<b>Total modelled costs</b>']+[f'<b>{money(v)}</b>' for v in costs],
    ['<b>Modelled profit / (loss)*</b>']+[f'<b>{money(v)}</b>' for v in profits],
    ['Cumulative modelled result*']+[money(v) for v in cumulative],
]
y = table(['Measure','Year 1','Year 2','Year 3'], rows,[WIDTH-234,78,78,78], y, total_rows=(6,7), padding=4.5)
y = note('*Includes initial device/testing costs; before founder pay, taxes, and financing. Exclusive sales and customer deployment costs are excluded. Start-up costs are charged in Year 1.', y, gap=15)
y = section('How Year 1 Revenue Is Calculated', y)
y = box('<b>Illustration: 100 average paid accounts; assumed 60/40 plan mix.</b><br/>60 monthly subscribers x $5 x 12 months = $3,600<br/>40 annual subscribers x $50 = $2,000<br/><b>Total annual subscription revenue = $5,600 before expenses.</b>', y, pad=10, gap=10)
y = section('Profitability and Break-even', y)
y = para('Year 1 revenue of $5,600 minus $3,830 in modelled costs leaves $1,770 before founder pay and taxes. At the assumed plan mix, each average paid account contributes $53.20 a year after payment fees ($56 x 95%). About 51 average paid accounts cover operating costs; 67 cover the $850 start-up budget as well.', y)
y = section('Risk and Funding', y)
y = para('At only 50 average paid accounts with the same plan mix, annual revenue would be $2,800 and the modelled loss $890. The launch still needs $850 up front plus cash for running costs before receipts arrive. Monthly cash flow and customer retention have not been modelled.', y, gap=15)
finish(y)
c.save()
print(f'Created: {OUT}')
print(f'Pages: {PAGE}; content bottom coordinates: {bottoms}')
print(f'Revenue: {revenues}; costs: {costs}; results: {profits}; cumulative: {cumulative}')
