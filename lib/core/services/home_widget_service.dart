import 'package:home_widget/home_widget.dart';

class HomeWidgetService {
  static const String androidWidgetName = 'NextPrayerWidgetProvider';
  static const String iosWidgetName = 'PrayerWidget';
  static const String groupId = 'group.com.example.mohtadon';

  /// Initializes the Home Widget service, especially setting up the App Group for iOS.
  static Future<void> init() async {
    await HomeWidget.setAppGroupId(groupId);
  }

  /// Updates the next prayer data and triggers the native widget update.
  static Future<void> updateNextPrayer({
    required String name,
    required String time,
    required String remainingTime,
    required double progress,
    required int targetTimeMillis,
  }) async {
    try {
      // Save data to shared preferences / app group
      await HomeWidget.saveWidgetData<String>('next_prayer_name', name);
      await HomeWidget.saveWidgetData<String>('next_prayer_time', time);
      await HomeWidget.saveWidgetData<String>(
        'next_prayer_remaining_time',
        remainingTime,
      );
      await HomeWidget.saveWidgetData<String>(
        'next_prayer_progress',
        progress.toString(),
      );
      await HomeWidget.saveWidgetData<String>(
        'next_prayer_target_time',
        targetTimeMillis.toString(),
      );

      // Trigger widget update
      await HomeWidget.updateWidget(
        name: androidWidgetName,
        iOSName: iosWidgetName,
      );
    } catch (e) {
      // Handle error gracefully
      // print('Error updating home widget: $e');
    }
  }
}
