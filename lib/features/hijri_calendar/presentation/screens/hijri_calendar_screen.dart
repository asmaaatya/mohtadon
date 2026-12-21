import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart' hide TextDirection;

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
    });
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final daysInMonth = _todayHijri.getDaysInMonth(_displayYear, _displayMonth);
    final firstDayGregorian = _todayHijri.hijriToGregorian(
      _displayYear,
      _displayMonth,
      1,
    );
    // Sunday = 0 .. Saturday = 6
    final leadingBlanks = firstDayGregorian.weekday % 7;

    final selectedGregorian = _todayHijri.hijriToGregorian(
      _displayYear,
      _displayMonth,
      _selectedDay.clamp(1, daysInMonth),
    );

    final monthName = _hijriMonthNames[_displayMonth - 1];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('التقويم الهجري'),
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
                  gradient: LinearGradient(
                    colors: [primary, primary.withOpacity(0.82)],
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
                  ],
                ),
              ),
              SizedBox(height: 20.h),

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
              SizedBox(height: 10.h),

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

              // Month Grid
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

                  return InkWell(
                    onTap: () => setState(() => _selectedDay = dayNum),
                    borderRadius: BorderRadius.circular(12.r),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? primary
                            : (isToday
                                  ? primary.withOpacity(0.15)
                                  : Theme.of(context).cardColor),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: isSelected || isToday
                              ? primary
                              : Colors.grey.withOpacity(0.18),
                        ),
                      ),
                      child: Text(
                        '$dayNum',
                        style: TextStyle(
                          fontWeight: isSelected || isToday
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected ? Colors.white : null,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
