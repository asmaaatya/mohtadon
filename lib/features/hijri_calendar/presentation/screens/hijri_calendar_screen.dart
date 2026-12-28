import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:mohtadon/core/services/seasonal_tools_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:mohtadon/features/fasting/fasting.dart';

class HijriCalendarScreen extends StatefulWidget {
  const HijriCalendarScreen({super.key});

  @override
  State<HijriCalendarScreen> createState() => _HijriCalendarScreenState();
}

class _HijriCalendarScreenState extends State<HijriCalendarScreen> {
  static const List<String> _weekDayHeaders = [
    'أحد',
    'إثنين',
    'ثلاثاء',
    'أربعاء',
    'خميس',
    'جمعة',
    'سبت',
  ];

  static const List<String> _hijriMonthNames = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  late HijriCalendar _todayHijri;
  late int _displayYear;
  late int _displayMonth;
  late int _selectedDay;

  DateTime _converterGregorian = DateTime.now();

  @override
  void initState() {
    super.initState();
    HijriCalendar.setLocal('ar');
    _todayHijri = HijriCalendar.now();
    _displayYear = _todayHijri.hYear;
    _displayMonth = _todayHijri.hMonth;
    _selectedDay = _todayHijri.hDay;
  }

  void _changeMonth(int delta) {
    setState(() {
      _displayMonth += delta;
      if (_displayMonth > 12) {
        _displayMonth = 1;
        _displayYear++;
      } else if (_displayMonth < 1) {
        _displayMonth = 12;
        _displayYear--;
      }
      final daysInMonth = _todayHijri.getDaysInMonth(
        _displayYear,
        _displayMonth,
      );
      if (_selectedDay > daysInMonth) {
        _selectedDay = daysInMonth;
      }
    });
  }

  void _goToToday() {
    setState(() {
      _displayYear = _todayHijri.hYear;
      _displayMonth = _todayHijri.hMonth;
      _selectedDay = _todayHijri.hDay;
      _converterGregorian = DateTime.now();
    });
  }

  Future<void> _pickGregorianToConvert() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _converterGregorian,
      firstDate: DateTime(1940),
      lastDate: DateTime(2075),
    );
    if (picked != null && mounted) {
      final h = HijriCalendar.fromDate(picked);
      setState(() {
        _converterGregorian = picked;
        _displayYear = h.hYear;
        _displayMonth = h.hMonth;
        _selectedDay = h.hDay;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final seasonal = di<SeasonalToolsService>();
    final daysInMonth = _todayHijri.getDaysInMonth(_displayYear, _displayMonth);
    final firstDayGregorian = _todayHijri.hijriToGregorian(
      _displayYear,
      _displayMonth,
      1,
    );
    final leadingBlanks = firstDayGregorian.weekday % 7;

    final selectedGregorian = _todayHijri.hijriToGregorian(
      _displayYear,
      _displayMonth,
      _selectedDay.clamp(1, daysInMonth),
    );

    final monthName = _hijriMonthNames[_displayMonth - 1];
    final convertedHijri = HijriCalendar.fromDate(_converterGregorian);
    final daysToRamadan = SeasonalToolsService.daysUntilRamadan(DateTime.now());

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('التقويم الهجري والمواسم'),
          actions: [
            TextButton(
              onPressed: _goToToday,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: const Text('اليوم'),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Selected Date Hero Card
              Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColorManager.primary,
                      AppColorManager.primaryDark,
                    ],
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                  ),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Column(
                  children: [
                    Text(
                      '$_selectedDay $monthName $_displayYear هـ',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'الموافق ${DateFormat('EEEE، d MMMM y', 'ar').format(selectedGregorian)} م',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14.sp,
                      ),
                    ),
                    if (_selectedDay >= 13 && _selectedDay <= 15) ...[
                      SizedBox(height: 8.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          'من الأيام البيض المباركة ☾',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 18.h),

              // Month Navigator
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: () => _changeMonth(-1),
                  ),
                  Text(
                    '$monthName $_displayYear هـ',
                    style: TextStyle(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: () => _changeMonth(1),
                  ),
                ],
              ),
              SizedBox(height: 8.h),

              // Weekday Header Row
              Row(
                children: _weekDayHeaders
                    .map(
                      (h) => Expanded(
                        child: Center(
                          child: Text(
                            h,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              color: primary,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              SizedBox(height: 10.h),

              // Month Grid with White Days Highlight
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                ),
                itemCount: leadingBlanks + daysInMonth,
                itemBuilder: (context, index) {
                  if (index < leadingBlanks) {
                    return const SizedBox.shrink();
                  }
                  final dayNum = index - leadingBlanks + 1;
                  final isToday =
                      _displayYear == _todayHijri.hYear &&
                      _displayMonth == _todayHijri.hMonth &&
                      dayNum == _todayHijri.hDay;
                  final isSelected = dayNum == _selectedDay;
                  final isWhite = dayNum >= 13 && dayNum <= 15;

                  return InkWell(
                    onTap: () => setState(() => _selectedDay = dayNum),
                    borderRadius: BorderRadius.circular(12.r),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? primary
                            : (isToday
                                  ? primary.withOpacity(0.16)
                                  : (isWhite
                                        ? AppColorManager.duaaAccent
                                              .withOpacity(0.12)
                                        : Theme.of(context).cardColor)),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: isSelected || isToday
                              ? primary
                              : (isWhite
                                    ? AppColorManager.duaaAccent.withOpacity(
                                        0.5,
                                      )
                                    : Colors.grey.withOpacity(0.18)),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$dayNum',
                            style: TextStyle(
                              fontWeight: isSelected || isToday || isWhite
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected ? Colors.white : null,
                              fontSize: 13.sp,
                            ),
                          ),
                          if (isWhite)
                            Container(
                              width: 4.w,
                              height: 4.w,
                              margin: EdgeInsets.only(top: 2.h),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.white
                                    : AppColorManager.duaaAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 8.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: const BoxDecoration(
                      color: AppColorManager.duaaAccent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    'الأيام البيض (13 • 14 • 15 هـ)',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 22.h),

              // Date Converter Card (Gregorian <-> Hijri)
              Text(
                'محوّل التاريخ (ميلادي ⇄ هجري)',
                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10.h),
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: primary.withOpacity(0.18)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'التاريخ الميلادي',
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            Text(
                              DateFormat(
                                'd MMMM y م',
                                'ar',
                              ).format(_converterGregorian),
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Icon(Icons.swap_horiz_rounded, color: primary),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'التاريخ الهجري',
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            Text(
                              '${convertedHijri.hDay} ${_hijriMonthNames[convertedHijri.hMonth - 1]} ${convertedHijri.hYear} هـ',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                color: primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    OutlinedButton.icon(
                      onPressed: _pickGregorianToConvert,
                      icon: const Icon(Icons.date_range_rounded),
                      label: const Text('اختر تاريخاً ميلادياً للتحويل'),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 22.h),

              // Seasonal Tools & Fasting Reminders (Opt-in)
              Text(
                'الأدوات الموسمية وتنبيهات الصيام (اختياري)',
                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10.h),
              ValueListenableBuilder<SeasonalToolsState>(
                valueListenable: seasonal.state,
                builder: (context, sState, _) {
                  return Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                      side: BorderSide(color: primary.withOpacity(0.18)),
                    ),
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text('تنبيه صيام الإثنين والخميس'),
                          subtitle: const Text(
                            'تذكير لطيف مساء الأحد والأربعاء الساعة 8 م',
                          ),
                          secondary: Icon(
                            Icons.calendar_today_rounded,
                            color: primary,
                          ),
                          value: sState.mondayThursdayEnabled,
                          activeThumbColor: primary,
                          onChanged: seasonal.setMondayThursdayEnabled,
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          title: const Text('تنبيه الأيام البيض (13-14-15 هـ)'),
                          subtitle: const Text(
                            'تذكير ليلة الثالث عشر من كل شهر هجري',
                          ),
                          secondary: const Icon(
                            Icons.nights_stay_outlined,
                            color: AppColorManager.duaaAccent,
                          ),
                          value: sState.whiteDaysEnabled,
                          activeThumbColor: primary,
                          onChanged: seasonal.setWhiteDaysEnabled,
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          title: const Text('وضع رمضان والعشر الأواخر'),
                          subtitle: Text(
                            daysToRamadan == 0
                                ? 'نحن في شهر رمضان المبارك — يعرض السحور والإفطار ودعاء ليلة القدر على الرئيسية'
                                : 'متبقي على رمضان $daysToRamadan يوماً — فعّله لإظهار كارت الاستعداد والعد التنازلي على الرئيسية',
                          ),
                          secondary: const Icon(
                            Icons.auto_awesome_rounded,
                            color: AppColorManager.hadithAccent,
                          ),
                          value: sState.ramadanModeEnabled,
                          activeThumbColor: primary,
                          onChanged: seasonal.setRamadanModeEnabled,
                        ),
                      ],
                    ),
                  );
                },
              ),
              SizedBox(height: 14.h),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                  side: BorderSide(color: primary.withOpacity(0.22)),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: primary.withOpacity(0.12),
                    foregroundColor: primary,
                    child: const Icon(Icons.nights_stay_rounded),
                  ),
                  title: const Text(
                    'متابعة الصيام وقضاء رمضان',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'سجّل صيامك اليومي، أيام القضاء، وتابع الأيام الفاضلة القادمة',
                  ),
                  trailing: Icon(Icons.chevron_left_rounded, color: primary),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const FastingScreen(),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 16.h),
            ],
          ),
        ),
      ),
    );
  }
}
