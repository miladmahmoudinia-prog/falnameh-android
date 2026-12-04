import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_date.dart';

/// ۱. فال ابجد کبیر سنتی (محاسبه ارزش عددی نام و نام مادر + نیت)
class AbjadScreen extends StatefulWidget {
  const AbjadScreen({super.key});

  @override
  State<AbjadScreen> createState() => _AbjadScreenState();
}

class _AbjadScreenState extends State<AbjadScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _motherCtrl = TextEditingController();
  Map<String, dynamic>? _result;

  static const Map<String, int> _abjadMap = {
    'ا': 1, 'آ': 1, 'أ': 1, 'إ': 1, 'ء': 1,
    'ب': 2, 'پ': 2,
    'ج': 3, 'چ': 3,
    'د': 4,
    'ه': 5, 'ة': 5,
    'و': 6, 'ؤ': 6,
    'ز': 7, 'ژ': 7,
    'ح': 8,
    'ط': 9,
    'ی': 10, 'ي': 10, 'ئ': 10,
    'ک': 20, 'ك': 20, 'گ': 20,
    'ل': 30,
    'م': 40,
    'ن': 50,
    'س': 60,
    'ع': 70,
    'ف': 80,
    'ص': 90,
    'ق': 100,
    'ر': 200,
    'ش': 300,
    'ت': 400,
    'ث': 500,
    'خ': 600,
    'ذ': 700,
    'ض': 800,
    'ظ': 900,
    'غ': 1000,
  };

  static const List<Map<String, String>> _twelveBurjOutcomes = [
    {
      'star': 'طالع ۱ — برج حَمَل (ستاره بهرام)',
      'status': 'بسیار نیک و پرامید',
      'desc': 'نیتی که در دل داری با گشایش و سربلندی همراه است. اندکی صبر در آغاز کار لازم است اما نتیجه نهایی به سود و کامروایی تو رقم می‌خورد.',
    },
    {
      'star': 'طالع ۲ — برج ثور (ستاره ناهید)',
      'status': 'سعد و پربرکت در روزی',
      'desc': 'از جانب مال، خریدوفروش یا پیمان عاطفی خیروبرکت فراوانی دیده می‌شود. با مشورت یک فرد امین گام بردار تا سود دوچندان ببری.',
    },
    {
      'star': 'طالع ۳ — برج جوزا (ستاره عطارد)',
      'status': 'گشایش از راه گفت‌وگو یا خبر',
      'desc': 'گره کار تو به دست یک پیام، نامه یا دیدار روشن باز می‌شود. از دودلی پرهیز کن و تصمیم خود را یک‌سره ساز.',
    },
    {
      'star': 'طالع ۴ — برج سرطان (ستاره قمر)',
      'status': 'نیازمند آرامش و رازداری',
      'desc': 'نیت تو شدنی است اما نباید پیش از به ثمر رسیدن، آن را نزد هر کسی بازگو کنی. با حفظ آرامش درونی، مقصود حاصل می‌شود.',
    },
    {
      'star': 'طالع ۵ — برج اسد (خورشید تابان)',
      'status': 'اقبال بلند و عزت اجتماعی',
      'desc': 'طالع تو بسیار روشن است! در کار اداری، شغلی یا نیت بزرگی که داری، پیروزی و سربلندی نصیبت خواهد شد.',
    },
    {
      'star': 'طالع ۶ — برج سنبله (خوشه چین)',
      'status': 'ثمر دادن تلاش پیوسته',
      'desc': 'هر اندازه در این کار دقت و نظم به خرج دهی، برداشتی شیرین‌تر خواهی داشت. از شتاب‌زدگی پرهیز کن که عاقبت کار نیکوست.',
    },
    {
      'star': 'طالع ۷ — برج میزان (ترازوی عدل)',
      'status': 'صلح، آشتی و توافق مبارک',
      'desc': 'اگر نیت شراکت، ازدواج یا رفع کدورت داری، ستاره توافق در طالع تو می‌درخشد و کار به صلح و شیرینی ختم می‌شود.',
    },
    {
      'star': 'طالع ۸ — برج عقرب (گذر از آزمون)',
      'status': 'احتیاط در گام اول، گشایش در پایان',
      'desc': 'در ابتدای این مسیر مانع کوچکی به چشم می‌خورد؛ بی‌گدار به آب نزن و جوانب احتیاط را رعایت کن تا به سلامت از پیچ عبور کنی.',
    },
    {
      'star': 'طالع ۹ — برج قوس (ستاره مشتری)',
      'status': 'سعد اکبر و گشایش سفر و کار',
      'desc': 'یکی از خوش‌یمن‌ترین طالع‌های ابجد! حمایت غیبی همراه توست و در سفر، معامله یا نیت قلبی‌ات گشایشی فراتر از انتظار رخ می‌دهد.',
    },
    {
      'star': 'طالع ۱۰ — برج جدی (ستاره زحل)',
      'status': 'دیررس اما بسیار ماندگار',
      'desc': 'این خواسته یک‌شبه حاصل نمی‌شود، اما با استقامت و بردباری به دستاوردی چنان محکم و پایدار تبدیل می‌شود که سال‌ها کامت را شیرین نگه می‌دارد.',
    },
    {
      'star': 'طالع ۱۱ — برج دلو (روشنایی ناگهانی)',
      'status': 'فرج از جایی که گمان نمی‌بری',
      'desc': 'کمک یا راه‌حلی نوآورانه از سوی دوستی نیک‌خواه به سراغت می‌آید و نگرانی اخیرت را برطرف می‌سازد.',
    },
    {
      'star': 'طالع ۱۲ — برج حوت (اجابت دعا)',
      'status': 'خیر معنوی و آرامش خاطر',
      'desc': 'نیت تو با خیر و برکت همراه است. صدقه یا کار نیکی در ابتدای کار انجام بده و با دلی مطمئن به مسیرت ادامه بده.',
    },
  ];

  int _calcAbjad(String s) {
    int sum = 0;
    for (int i = 0; i < s.length; i++) {
      sum += _abjadMap[s[i]] ?? 0;
    }
    return sum;
  }

  void _calculate() {
    final n = _nameCtrl.text.trim();
    final m = _motherCtrl.text.trim();
    if (n.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لطفاً دست‌کم نام خودتان را به فارسی وارد کنید')),
      );
      return;
    }
    final nVal = _calcAbjad(n);
    final mVal = m.isEmpty ? 45 : _calcAbjad(m); // ۴۵ ابجد «آدم» در صورت خالی بودن
    final total = nVal + mVal;
    int rem = total % 12;
    if (rem == 0) rem = 12;

    setState(() {
      _result = {
        'nameVal': nVal,
        'motherVal': mVal,
        'total': total,
        'rem': rem,
        'data': _twelveBurjOutcomes[rem - 1],
      };
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _motherCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حساب ابجد کبیر و طالع نام')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'محاسبه عدد ابجد کبیر و ستاره طالع',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'در علم حروف کهن ایرانی، از جمع ابجد کبیرِ نام شخص و نام مادر و تقسیم بر ۱۲ برج فلکی، ستاره طالع و حکم نیت استخراج می‌شود.',
                    style: TextStyle(fontSize: 13, height: 1.7),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      labelText: 'نام کوچک شما (به فارسی)',
                      hintText: 'مثلاً: میلاد',
                      prefixIcon: const Icon(Icons.badge_outlined, color: AppTheme.royalGold),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _motherCtrl,
                    decoration: InputDecoration(
                      labelText: 'نام مادر (اختیاری — برای دقت سنتی)',
                      prefixIcon: const Icon(Icons.favorite_outline_rounded, color: AppTheme.royalGold),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: _calculate,
                    icon: const Icon(Icons.calculate_outlined),
                    label: const Text('محاسبه ابجد کبیر و مشاهده طالع'),
                  ),
                ],
              ),
            ),
          ),
          if (_result != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF1A2442), Color(0xFF0E3934)]),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppTheme.royalGold.withOpacity(0.5)),
              ),
              child: Column(
                children: [
                  Text(
                    'جمع کل ابجد کبیر: ${JalaliDate.toPersianDigits('${_result!['total']}')}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.brightGold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'ابجد نام: ${JalaliDate.toPersianDigits('${_result!['nameVal']}')} • باقیمانده بر ۱۲: ${JalaliDate.toPersianDigits('${_result!['rem']}')}',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const Divider(height: 24, color: Colors.white24),
                  Text(
                    (_result!['data'] as Map<String, String>)['star']!,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'حکم فال: ${(_result!['data'] as Map<String, String>)['status']!}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.turquoiseGlow,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    (_result!['data'] as Map<String, String>)['desc']!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.8),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// ۲. راهنمای جامع سنگ‌های ماه تولد و خواص انرژی
class GemstonesGuideScreen extends StatelessWidget {
  const GemstonesGuideScreen({super.key});

  static const List<Map<String, String>> _stones = [
    {'m': 'فروردین', 's': 'الماس و عقیق سرخ', 'p': 'افزایش شجاعت، تمرکز اراده و جذب موفقیت در آغاز کارهای نو'},
    {'m': 'اردیبهشت', 's': 'زمرد سبز و فیروزه', 'p': 'آرامش قلب، برکت مالی پایدار و تقویت مهر و وفاداری'},
    {'m': 'خرداد', 's': 'عقیق سلیمانی و مروارید', 'p': 'تعادل ذهن، شیوایی کلام و محافظت در برابر پراکندگی فکر'},
    {'m': 'تیر', 's': 'مروارید و سنگ ماه', 'p': 'تقویت حس ششم، آرامش عواطف و صفای کانون خانواده'},
    {'m': 'مرداد', 's': 'یاقوت زرد و کهربا', 'p': 'درخشش کاریزما، نشاط حیاتی و جذب ثروت و اعتبار'},
    {'m': 'شهریور', 's': 'یشم و یاقوت کبود', 'p': 'وضوح تحلیل، رفع خستگی ذهنی و نظم‌بخشیدن به انرژی روزانه'},
    {'m': 'مهر', 's': 'اپال و لاجورد', 'p': 'تعادل روحی، الهام هنری و ایجاد هارمونی در روابط انسانی'},
    {'m': 'آبان', 's': 'توپاز طلایی و عقیق سرخ', 'p': 'نفوذ کلام، محافظت از هاله انرژی و تقویت اراده درونی'},
    {'m': 'آذر', 's': 'فیروزه نیشابوری و آمیتیست', 'p': 'گشایش در سفر و کسب‌وکار، خوش‌اقبالی و دوری از چشم‌زخم'},
    {'m': 'دی', 's': 'عقیق سیاه (اونیکس) و گارنت', 'p': 'استقامت، وقار، تمرکز بر اهداف کلان و دفع انرژی‌های منفی'},
    {'m': 'بهمن', 's': 'آکوامارین و آمیتیست', 'p': 'شکوفایی خلاقیت، آرامش اعصاب و تقویت بصیرت آینده‌نگر'},
    {'m': 'اسفند', 's': 'یاقوت کبود و سنگ قمر', 'p': 'لطافت روح، الهام شاعرانه و محافظت عاطفی از دل‌های حساس'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('دایرةالمعارف سنگ‌های ماه تولد')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _stones.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (ctx, i) {
          final item = _stones[i];
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              leading: CircleAvatar(
                backgroundColor: AppTheme.royalGold.withOpacity(0.18),
                child: const Icon(Icons.diamond_rounded, color: AppTheme.royalGold),
              ),
              title: Text(
                '${item['m']} — ${item['s']}',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(item['p']!, style: const TextStyle(height: 1.6, fontSize: 13)),
              ),
            ),
          );
        },
      ),
    );
  }
}
