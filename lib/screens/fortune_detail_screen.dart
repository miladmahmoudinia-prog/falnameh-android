import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../services/fortune_service.dart';

class FortuneDetailScreen extends StatelessWidget {
  final dynamic fortuneType;

  const FortuneDetailScreen({Key? key, required this.fortuneType}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(fortuneType.title),
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color(0xFF8B4513),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Consumer<UserModel>(
            builder: (context, userModel, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 24),
                  _buildContent(userModel),
                  const SizedBox(height: 24),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            HexColor(fortuneType.color).withOpacity(0.8),
            HexColor(fortuneType.color).withOpacity(0.5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            fortuneType.icon,
            style: const TextStyle(fontSize: 60),
          ),
          const SizedBox(height: 16),
          Text(
            fortuneType.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            fortuneType.description,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildContent(UserModel userModel) {
    switch (fortuneType.id) {
      case 'birthday':
        return _buildBirthdayFortune(userModel);
      case 'animal':
        return _buildAnimalFortune(userModel);
      case 'zodiac':
        return _buildZodiacFortune(userModel);
      case 'marriage':
        return _buildMarriageFortune(userModel);
      case 'daily':
        return _buildDailyFortune();
      case 'coffee':
        return _buildCoffeeFortune();
      case 'hafez':
        return _buildHafezFortune();
      case 'cards':
        return _buildCardsFortune();
      default:
        return Container();
    }
  }

  Widget _buildBirthdayFortune(UserModel userModel) {
    final birthDate = userModel.birthDate ?? '';
    final parts = birthDate.split('/');
    if (parts.isEmpty) return const SizedBox();

    final month = int.tryParse(parts.isNotEmpty ? parts[1] : '1') ?? 1;
    final fortune = FortuneService.birthdayFortunes[month];

    if (fortune == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoCard('ماه تولد', fortune.monthName),
        const SizedBox(height: 12),
        _buildInfoCard('توضیح', fortune.description),
        const SizedBox(height: 12),
        _buildInfoCard('شخصیت', fortune.personality),
        const SizedBox(height: 12),
        _buildInfoCard('سازگاری', fortune.compatibility),
        const SizedBox(height: 12),
        _buildInfoCard('رنگ شاگون', fortune.luckyColor),
        const SizedBox(height: 12),
        _buildInfoCard('عدد شاگون', fortune.luckyNumber),
        const SizedBox(height: 12),
        _buildInfoCard('سنگ', fortune.stone),
      ],
    );
  }

  Widget _buildAnimalFortune(UserModel userModel) {
    final birthDate = userModel.birthDate ?? '';
    final parts = birthDate.split('/');
    if (parts.isEmpty) return const SizedBox();

    final year = int.tryParse(parts.isNotEmpty ? parts[0] : '1300') ?? 1300;
    final animal = FortuneService.getChineseZodiac(year);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoCard('سال تولد', birthDate),
        const SizedBox(height: 12),
        _buildInfoCard('حیوان سال', animal),
        const SizedBox(height: 12),
        _buildBigCard(
          'توضیحات',
          'افرادی که در سال $animal متولد شده‌اند، دارای خصوصیات منحصربه‌فردی هستند. این حیوان نماد شخصیت و رفتار آنها در سراسر زندگی است.',
        ),
        const SizedBox(height: 12),
        _buildBigCard(
          'سازگاری',
          'سازگاری با سایر علائم حیوانی برای روابط و ازدواج بسیار مهم است. هر حیوان با حیواناتی خاص بیشتر سازگاری دارد.',
        ),
      ],
    );
  }

  Widget _buildZodiacFortune(UserModel userModel) {
    final birthDate = userModel.birthDate ?? '';
    final parts = birthDate.split('/');
    if (parts.length < 3) return const SizedBox();

    final month = int.tryParse(parts[1]) ?? 1;
    final day = int.tryParse(parts[2]) ?? 1;
    final zodiac = FortuneService.getZodiacSign(month, day);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoCard('تاریخ تولد', birthDate),
        const SizedBox(height: 12),
        _buildInfoCard('برج', zodiac),
        const SizedBox(height: 12),
        _buildBigCard(
          'ویژگی‌های برج',
          'هر برج دارای ویژگی‌ها و خصوصیات خاصی است. این‌ها بر روی شخصیت، احساسات و بخت شما تأثیر می‌گذارند.',
        ),
        const SizedBox(height: 12),
        _buildBigCard(
          'نیروی ستاره‌ها',
          'ستاره‌ها هر روز بر شما تأثیر می‌گذارند. امروز روز خاصی برای شما است و باید به این تأثیرات توجه کنید.',
        ),
      ],
    );
  }

  Widget _buildMarriageFortune(UserModel userModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBigCard(
          'فال ازدواج شما',
          'ازدواج یک تصمیم مهم در زندگی است. این فال بر اساس اطلاعات شما و برج نجومی شما، آینده ازدواجی شما را پیش‌بینی می‌کند.',
        ),
        const SizedBox(height: 12),
        _buildBigCard(
          'سازگاری',
          'سازگاری بین دو نفر بر اساس برج‌های نجومی، سن، و خصوصیات شخصیتی تعیین می‌شود.',
        ),
        const SizedBox(height: 12),
        _buildBigCard(
          'پیش‌بینی',
          'ستاره‌های شما برای سال‌های آینده بسیار مثبت هستند. این فال نشان می‌دهد که زمان مناسبی برای تشکیل خانواده است.',
        ),
      ],
    );
  }

  Widget _buildDailyFortune() {
    final fortune = FortuneService.getDailyFortune();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBigCard(
          'فال امروز',
          fortune,
        ),
        const SizedBox(height: 12),
        _buildBigCard(
          'نکات مهم',
          'امروز برای تصمیم‌گیری‌های مهم روز خوبی است. به احساس داخلی خود گوش دهید.',
        ),
        const SizedBox(height: 12),
        _buildBigCard(
          'توصیه',
          'روز را با انرژی مثبت شروع کنید. به دنبال فرصت‌های جدید باشید.',
        ),
      ],
    );
  }

  Widget _buildCoffeeFortune() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBigCard(
          'فال قهوه',
          'برای مشاهده فال قهوه، ابتدا قهوه را بنوشید و فنجان را بالاپایین کنید. سپس شکل و نقوش داخل فنجان را مشاهده کنید.',
        ),
        const SizedBox(height: 12),
        _buildBigCard(
          'تفسیر نقوش',
          'نقوش قهوه بسیار متنوع هستند. هر نقش و شکل معنی خاصی دارد.',
        ),
        const SizedBox(height: 12),
        _buildBigCard(
          'معنی عام',
          'قهوه‌ریزی ایرانی یکی از قدیمی‌ترین روش‌های فال‌گیری است که اعتقاد می‌شود آینده را پیش‌بینی می‌کند.',
        ),
      ],
    );
  }

  Widget _buildHafezFortune() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBigCard(
          'فال حافظ',
          'دیوان حافظ یکی از مقدس‌ترین کتاب‌های ایرانی است. استخاره از حافظ به طور سنتی برای راهنمایی در تصمیم‌گیری‌های مهم استفاده می‌شود.',
        ),
        const SizedBox(height: 12),
        _buildBigCard(
          'نحوه استخاره',
          'برای استخاره، آرزویی در دل داشته باشید و دیوان حافظ را باز کنید. شعری که می‌بینید پاسخ شما است.',
        ),
        const SizedBox(height: 12),
        _buildBigCard(
          'معنی',
          'شاعری از حافظ تمام عمق و حکمت شرقی را دارد. هر بیت پر از معاني است.',
        ),
      ],
    );
  }

  Widget _buildCardsFortune() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBigCard(
          'فال تاروت',
          'تاروت یک سیستم باستانی برای فال‌گیری است. ۷۸ کارت مختلف هر کدام معنی خاصی دارند.',
        ),
        const SizedBox(height: 12),
        _buildBigCard(
          'نحوه بازی',
          'برای فال تاروت، کارت‌ها را مخلوط کنید و سه کارت را انتخاب کنید. هر کارت بخشی از پیام‌ها است.',
        ),
        const SizedBox(height: 12),
        _buildBigCard(
          'تفسیر',
          'هر کارت دارای معنی پیش و پس است. ترکیب کارت‌ها داستانی برای شما می‌گویند.',
        ),
      ],
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF8B4513).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF8B4513).withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF8B4513),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBigCard(String title, String content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF8B4513).withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF8B4513).withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF8B4513),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
              color: Colors.black87,
            ),
            textAlign: TextAlign.justify,
          ),
        ],
      ),
    );
  }
}

class HexColor extends Color {
  static int _getColorFromHex(String hexColor) {
    hexColor = hexColor.toUpperCase().replaceAll('#', '');
    if (hexColor.length == 6) {
      hexColor = 'FF' + hexColor;
    }
    return int.parse(hexColor, radix: 16);
  }

  HexColor(final String hexColor) : super(_getColorFromHex(hexColor));
}
