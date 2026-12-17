from csv import DictReader
from datetime import date
from pathlib import Path

from docx import Document
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.shared import Cm, Pt, RGBColor
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

ROOT = Path(__file__).resolve().parents[2]
RESULTS = ROOT / "results" / "husm"
OUT = ROOT / "گزارش_خلاصه_پروژه_PPG.docx"
NAVY, TEAL, GRAY, PALE, DARK = "17365D", "168C8C", "64748B", "F3F6F9", "202A35"

def fa(value):
    table = str.maketrans("0123456789.,", "۰۱۲۳۴۵۶۷۸۹٫٬")
    return str(value).translate(table)

def pct(value):
    return fa(f"{float(value):.2f}") + "٪"

def number(value):
    return fa(f"{int(value):,}")

with (RESULTS / "summary.csv").open(encoding="utf-8-sig", newline="") as f:
    summary_rows = {r["Group"]: r for r in DictReader(f)}
with (RESULTS / "per_record.csv").open(encoding="utf-8-sig", newline="") as f:
    record_rows = list(DictReader(f))

all_row = summary_rows["All"]
rest_row, walk_row, recovery_row = (summary_rows[k] for k in ("Rest", "Walk", "Recovery"))
low_records = sorted(record_rows, key=lambda r: float(r["PaperScore_pct"]))[:2]

doc = Document()
sec = doc.sections[0]
sec.page_width, sec.page_height = Cm(21), Cm(29.7)
sec.top_margin, sec.bottom_margin = Cm(1.35), Cm(1.25)
sec.left_margin, sec.right_margin = Cm(1.5), Cm(1.5)
sec.header_distance, sec.footer_distance = Cm(0.55), Cm(0.55)

def set_font(run, size=10, bold=False, color=DARK):
    run.font.name = "Tahoma"
    rpr = run._element.get_or_add_rPr()
    rfonts = rpr.rFonts
    if rfonts is None:
        rfonts = OxmlElement("w:rFonts")
        rpr.insert(0, rfonts)
    rfonts.set(qn("w:ascii"), "Tahoma")
    rfonts.set(qn("w:hAnsi"), "Tahoma")
    rfonts.set(qn("w:eastAsia"), "Tahoma")
    rfonts.set(qn("w:cs"), "Tahoma")
    rtl = OxmlElement("w:rtl")
    rtl.set(qn("w:val"), "1")
    rpr.append(rtl)
    run.font.size = Pt(size)
    run.bold = bold
    run.font.color.rgb = RGBColor.from_string(color)
    return run

def set_rtl(p, align=WD_ALIGN_PARAGRAPH.RIGHT, after=3, before=0, spacing=1.08):
    p.alignment = align
    pf = p.paragraph_format
    pf.space_after, pf.space_before, pf.line_spacing = Pt(after), Pt(before), spacing
    ppr = p._p.get_or_add_pPr()
    bidi = OxmlElement("w:bidi")
    bidi.set(qn("w:val"), "1")
    ppr.append(bidi)
    return p

def add_para(value, size=10, bold=False, color=DARK, after=3, before=0):
    p = set_rtl(doc.add_paragraph(), after=after, before=before)
    set_font(p.add_run(value), size, bold, color)
    return p

def add_heading(value, size=12):
    return add_para(value, size, True, NAVY, after=4, before=6)

def add_table(headers, rows, widths, font_size=9):
    t = doc.add_table(rows=1, cols=len(headers))
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    t.autofit = False
    t.style = "Table Grid"
    t._tbl.tblPr.append(OxmlElement("w:bidiVisual"))
    for i, value in enumerate(headers):
        cell = t.rows[0].cells[i]
        cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
        shade = OxmlElement("w:shd")
        shade.set(qn("w:fill"), NAVY)
        cell._tc.get_or_add_tcPr().append(shade)
        p = set_rtl(cell.paragraphs[0], after=1, before=1, spacing=1)
        set_font(p.add_run(value), font_size, True, "FFFFFF")
    for ri, row in enumerate(rows):
        cells = t.add_row().cells
        for ci, value in enumerate(row):
            cell = cells[ci]
            cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
            if ri % 2:
                shade = OxmlElement("w:shd")
                shade.set(qn("w:fill"), PALE)
                cell._tc.get_or_add_tcPr().append(shade)
            p = set_rtl(cell.paragraphs[0], after=1, before=1, spacing=1)
            set_font(p.add_run(str(value)), font_size, False, DARK)
    for row in t.rows:
        for i, width in enumerate(widths):
            row.cells[i].width = Cm(width)
    spacer = doc.add_paragraph()
    spacer.paragraph_format.space_after = Pt(0)
    spacer.paragraph_format.space_before = Pt(0)
    return t

def add_image(name, width):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(0)
    p.paragraph_format.space_after = Pt(0)
    p.add_run().add_picture(str(RESULTS / name), width=Cm(width))

def add_caption(value):
    add_para(value, 8.5, False, GRAY, after=4, before=1)

normal = doc.styles["Normal"]
normal.font.name = "Tahoma"
normal_rpr = normal._element.get_or_add_rPr()
normal_fonts = normal_rpr.rFonts
if normal_fonts is None:
    normal_fonts = OxmlElement("w:rFonts")
    normal_rpr.insert(0, normal_fonts)
for font_key in ("ascii", "hAnsi", "eastAsia", "cs"):
    normal_fonts.set(qn("w:" + font_key), "Tahoma")
normal.font.size = Pt(10)

p = set_rtl(sec.header.paragraphs[0], after=0)
set_font(p.add_run("گزارش کوتاه پروژه تخمین ضربان قلب از سیگنال PPG"), 8, False, GRAY)
p = set_rtl(sec.footer.paragraphs[0], WD_ALIGN_PARAGRAPH.CENTER, after=0)
set_font(p.add_run("پیاده‌سازی MATLAB  |  "), 8, False, GRAY)
field = OxmlElement("w:fldSimple")
field.set(qn("w:instr"), "PAGE")
p._p.append(field)

p = set_rtl(doc.add_paragraph(), after=2, before=2, spacing=1)
set_font(p.add_run("تخمین ضربان قلب از سیگنال PPG"), 22, True, NAVY)
add_para("گزارش خلاصه پیاده‌سازی، مراحل کد و نتایج", 11, False, TEAL, after=8)
add_para(
    "در این پروژه، سیگنال PPG پردازش می‌شود تا قله‌های مربوط به ضربان قلب پیدا شوند. "
    "برای تشخیص قله‌ها از روش کلاسیک Elgendi (2013)، روش چهارم، استفاده شده است. "
    "پس از تشخیص قله‌ها، فاصله زمانی بین آن‌ها محاسبه و ضربان قلب بر حسب BPM تخمین زده می‌شود.",
    10, after=5
)

add_heading("داده‌های استفاده‌شده")
add_para(
    "ارزیابی روی دیتاست HUSM انجام شد: ۲۲ فرد، ۶۶ رکورد و "
    + number(all_row["ReferencePeaks"]) +
    " قله مرجع که به‌صورت دستی علامت‌گذاری شده‌اند. فرکانس نمونه‌برداری ۲۰۰ هرتز است "
    "و هر رکورد تقریباً یک دقیقه طول دارد. منبع داده: مجموعه HUSM؛ رکورد زنوودو شماره ۸۲۸۰۱۲۷.",
    9.6, after=4
)

add_heading("مراحل اصلی کد")
steps = [
    ("۱. خواندن داده‌ها", "تابع loadHUSMRecord.m سیگنال PPG و نقاط مرجع را می‌خواند و صحت و محدوده داده‌ها را بررسی می‌کند."),
    ("۲. آماده‌سازی سیگنال", "در detectSystolicPeaks.m ورودی از رابطه ۱ منهای IRsignal ساخته می‌شود؛ سپس فیلتر Butterworth با بازه ۰٫۵ تا ۸ هرتز اعمال می‌شود. بخش‌های منفی حذف و سیگنال به توان دو می‌رسد."),
    ("۳. پیدا کردن قله‌ها", "دو میانگین متحرک با پنجره‌های ۱۱۱ و ۶۶۷ میلی‌ثانیه ساخته می‌شوند. آستانه پویا با ضریب ۰٫۰۲ محاسبه و نواحی کاندید مشخص می‌شوند؛ بیشینه هر ناحیه به‌عنوان قله انتخاب می‌شود."),
    ("۴. ارزیابی و محاسبه ضربان", "تابع evaluatePeakDetection.m قله‌ها را با نقاط مرجع، با تلورانس ±۵۰ میلی‌ثانیه، مقایسه می‌کند. تابع estimateHeartRate.m فاصله بین قله‌ها را به BPM تبدیل می‌کند.")
]
for label, body in steps:
    p = set_rtl(doc.add_paragraph(), after=3, spacing=1.04)
    set_font(p.add_run(label + " — "), 9.5, True, TEAL)
    set_font(p.add_run(body), 9.3, False, DARK)
add_para("فایل main.m این مراحل را به ترتیب اجرا می‌کند و معیارهای ارزیابی و نمودارها را ذخیره می‌کند.", 9.2, False, GRAY, after=3)

add_heading("پارامترهای اصلی الگوریتم", 11.5)
add_table(
    ["پارامتر", "مقدار", "پارامتر", "مقدار"],
    [
        ("فرکانس نمونه‌برداری", "۲۰۰ هرتز", "باند فیلتر", "۰٫۵ تا ۸ هرتز"),
        ("فیلتر Butterworth", "مرتبه ۲", "پنجره W1", "۱۱۱ ms (۲۳ نمونه)"),
        ("پنجره W2", "۶۶۷ ms (۱۳۳ نمونه)", "ضریب β", "۰٫۰۲"),
        ("تلورانس تطبیق", "±۵۰ ms", "روش", "Elgendi IV"),
    ],
    [4.5, 4.2, 4.5, 4.2], 8.3
)

doc.add_page_break()
add_heading("نتایج کلی", 14)
add_para(
    "اجرای کامل پروژه با MATLAB R2025a انجام شد. هر ۶۶ رکورد پردازش شدند و تست‌های واحد، "
    "اجرای دیتاست و ذخیره خروجی‌ها با موفقیت به پایان رسیدند.",
    9.5, after=4
)
add_table(
    ["معیار", "نتیجه"],
    [
        ("قله درست تشخیص‌داده‌شده (TP)", number(all_row["TP"])),
        ("قله اشتباه تشخیص‌داده‌شده (FP)", number(all_row["FP"])),
        ("قله مرجع ازدست‌رفته (FN)", number(all_row["FN"])),
        ("حساسیت (Sensitivity)", pct(all_row["Sensitivity_pct"])),
        ("صحت پیش‌بینی مثبت (Positive Predictivity)", pct(all_row["PositivePredictivity_pct"])),
        ("امتیاز میانگین دو معیار", pct(all_row["PaperScore_pct"])),
        ("میانگین خطای زمانی قله‌ها", fa(f'{float(all_row["MeanAbsTimingError_ms"]):.2f}') + " میلی‌ثانیه"),
        ("میانگین خطای تخمین ضربان رکوردها", fa(f'{float(all_row["HR_MAE_BPM"]):.2f}') + " BPM"),
    ],
    [10.5, 7.0], 8.8
)
add_para(
    "امتیاز میانگین دو معیار، میانگین حساسیت و صحت پیش‌بینی مثبت است؛ بنابراین نباید آن را با دقت طبقه‌بندی اشتباه گرفت.",
    8.6, False, GRAY, after=3
)
add_heading("نتیجه در سه وضعیت ثبت سیگنال", 11.5)
add_table(
    ["وضعیت", "Sensitivity", "Positive Predictivity", "امتیاز"],
    [
        ("استراحت", pct(rest_row["Sensitivity_pct"]), pct(rest_row["PositivePredictivity_pct"]), pct(rest_row["PaperScore_pct"])),
        ("راه‌رفتن", pct(walk_row["Sensitivity_pct"]), pct(walk_row["PositivePredictivity_pct"]), pct(walk_row["PaperScore_pct"])),
        ("بازیابی", pct(recovery_row["Sensitivity_pct"]), pct(recovery_row["PositivePredictivity_pct"]), pct(recovery_row["PaperScore_pct"])),
    ],
    [4.1, 4.3, 5.2, 4.0], 8.2
)
add_heading("سیگنال و نقاط مرجع", 11.5)
add_image("ppg_annotations.png", 13.7)
add_caption("شکل ۱ ـ نمونه سیگنال‌های PPG در سه وضعیت استراحت، راه‌رفتن و بازیابی؛ دایره‌های قرمز محل قله‌های مرجع را نشان می‌دهند.")

doc.add_page_break()
add_heading("مراحل پردازش و خروجی تشخیص", 14)
add_para(
    "نمودار اول مراحل میانی الگوریتم را نشان می‌دهد: فیلترکردن سیگنال، حذف بخش منفی و توان دوم، "
    "محاسبه میانگین‌های متحرک و تعیین نواحی کاندید برای تشخیص قله.",
    9.2, after=2
)
add_image("ppg_processing.png", 12.5)
add_caption("شکل ۲ ـ مراحل میانی پردازش سیگنال با الگوریتم الگندی.")
add_para(
    "در نمودار بعدی، قله‌های تشخیص‌داده‌شده با نقاط مرجع مقایسه شده‌اند. نمودار پایین نیز ضربان "
    "محاسبه‌شده از قله‌های الگوریتم را در کنار ضربان حاصل از نشانه‌گذاری‌های مرجع نشان می‌دهد.",
    9.2, after=2
)
add_image("ppg_detection.png", 12.5)
add_caption("شکل ۳ ـ مقایسه قله‌های تشخیص‌داده‌شده با مرجع و مقایسه ضربان محاسبه‌شده.")
add_heading("جمع‌بندی", 11.5)
low_text = " و ".join(
    fa(f'{float(r["PaperScore_pct"]):.2f}') + "٪" for r in low_records
)
add_para(
    "در مجموع، الگوریتم عملکرد مناسبی دارد؛ اما دو رکورد با امتیاز پایین ("
    + low_text +
    ") نیازمند بررسی جداگانه‌اند. نسخه فعلی آفلاین است و ارزیابی روی HUSM، "
    "بازتولید مستقیم مطالعه اصلی محسوب نمی‌شود.",
    8.9, after=3
)
p = set_rtl(doc.add_paragraph(), after=1, spacing=1)
set_font(p.add_run("مخزن پروژه: "), 8, True, GRAY)
set_font(p.add_run("github.com/MehdiGhouryani/PPG_Heart_Rate_Estimation"), 8, False, TEAL)
add_para("تاریخ تهیه گزارش: " + fa(date.today().isoformat()), 7.8, False, GRAY, after=0)

doc.core_properties.title = "گزارش پروژه تخمین ضربان قلب از سیگنال PPG"
doc.core_properties.subject = "پیاده‌سازی MATLAB و ارزیابی روی دیتاست HUSM"
doc.core_properties.author = ""
doc.core_properties.last_modified_by = ""
doc.save(OUT)
print(f"Report created: {OUT}")
