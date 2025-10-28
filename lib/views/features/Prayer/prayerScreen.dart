import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/common/widgets/TIconSvg.dart';
import 'package:muslim_calendar/common/widgets/backHandler.dart';
import 'package:muslim_calendar/common/widgets/custom_app_bar.dart';
import 'package:muslim_calendar/controllers/commonControllers/navController.dart';
import 'package:muslim_calendar/routes/app_routes.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import '../../../controllers/features/prayerController.dart';
import '../../../utils/constants/sizes.dart';
import '../../../utils/helpers/user_preference.dart';

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  @override
  void initState() {
    super.initState();
    // Notify controller that screen is now active
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        final controller = Get.find<PrayerController>();
        controller.onScreenActive();
      } catch (e) {
        print("Controller not found in initState: $e");
      }
    });
  }

  @override
  void dispose() {
    // Stop the timer when screen is disposed
    try {
      final controller = Get.find<PrayerController>();
      controller.onScreenInactive();
    } catch (e) {
      print("Controller not found in dispose: $e");
    }
    super.dispose();
  }

  double _getResponsiveFontSize(BuildContext context, double baseSize) {
    const double baseWidth = 412.0;
    final double screenWidth = MediaQuery.of(context).size.width;
    final double scaleFactor = screenWidth / baseWidth;
    final double clampedScale = scaleFactor.clamp(0.85, 1.15);
    return baseSize * clampedScale;
  }

  @override
  Widget build(BuildContext context) {
    final PrayerController controller = Get.find<PrayerController>();

    return BackHandler(
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: CustomAppBar(
          title: "",
          showLeading: true,
          showOtherIcons: false,
          showViewTypeIcon: false,
          showSearch: false,
          bgColor: Colors.white,
          onLeadingTap: () {
            final navController = Get.find<NavController>();
            navController.resetIndex();
          },
        ),
        body: SafeArea(
          bottom: true,
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(
                child: CircularProgressIndicator(color: TColors.primary),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildHeader(context),
                const SizedBox(height: TSizes.spaceBtwInputFields),
                _buildNextPrayerCard(context, controller),
                const SizedBox(height: 16),
                _buildDateNav(context, controller),
                const SizedBox(height: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 50),
                    child: Obx(() => _buildPrayerList(context, controller)),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  // --------------------------------------------------------------------
  // Widgets
  // --------------------------------------------------------------------

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          const Expanded(child: SizedBox.shrink()),
          Text(
            "prayerTimes".tr,
            style: TextStyle(
              color: Colors.black,
              fontSize: _getResponsiveFontSize(context, 16),
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: () => Get.toNamed(AppRoutes.prayerSettings),
                child: TIconSvg.buildSvgPicture(
                  src: 'assets/icons/rivet-icons_settings.svg',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextPrayerCard(
      BuildContext context, PrayerController controller) {
    final List<Map<String, dynamic>> conventions = [
      {"id": 0, "name": "Jafari / Shia Ithna-Ashari"},
      {"id": 1, "name": "University of Islamic Sciences, Karachi"},
      {"id": 2, "name": "Islamic Society of North America"},
      {"id": 3, "name": "Muslim World League"},
      {"id": 4, "name": "Umm Al-Qura University, Makkah"},
      {"id": 5, "name": "Egyptian General Authority of Survey"},
      {"id": 7, "name": "Institute of Geophysics, University of Tehran"},
      {"id": 8, "name": "Gulf Region"},
      {"id": 9, "name": "Kuwait"},
      {"id": 10, "name": "Qatar"},
      {"id": 11, "name": "Majlis Ugama Islam Singapura, Singapore"},
      {"id": 12, "name": "Union Organization islamic de France"},
      {"id": 13, "name": "Diyanet İşleri Başkanlığı, Turkey"},
      {"id": 14, "name": "Spiritual Administration of Muslims of Russia"},
      {"id": 15, "name": "Moonsighting Committee Worldwide"},
      {"id": 16, "name": "Dubai (experimental)"},
      {"id": 17, "name": "Jabatan Kemajuan Islam Malaysia (JAKIM)"},
      {"id": 18, "name": "Tunisia"},
      {"id": 19, "name": "Algeria"},
      {"id": 20, "name": "KEMENAG - Indonesia"},
      {"id": 21, "name": "Morocco"},
      {"id": 22, "name": "Comunidade Islamica de Lisboa"},
      {"id": 23, "name": "Ministry of Awqaf - Jordan"},
    ];

    final storedId = UserPreferencesUtils.conventionId;
    final id =
        storedId != null && storedId.isNotEmpty ? int.parse(storedId) : 1;
    final selectedConvention = conventions.firstWhere((c) => c["id"] == id);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 120),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF4CAF93), Color(0xFF45A085)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: 0.6,
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: SizedBox(
                    width: 200,
                    child: Image.asset(
                      'assets/icons/prayerIcons/mosque_png.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox(),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Obx(() {
                    return Text(
                      controller.remainingTime.value.isEmpty
                          ? "Calculating..."
                          : controller.remainingTime.value,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: _getResponsiveFontSize(context, 18),
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    );
                  }),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.location_on,
                          color: Colors.white,
                          size: _getResponsiveFontSize(context, 20)),
                      const SizedBox(width: 6),
                      Obx(() => Flexible(
                            child: Text(
                              controller.locationName.value,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: _getResponsiveFontSize(context, 16),
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          )),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${selectedConvention["name"]}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: _getResponsiveFontSize(context, 11),
                    ),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateNav(BuildContext context, PrayerController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(Icons.chevron_left,
                color: TColors.primary,
                size: _getResponsiveFontSize(context, 32)),
            onPressed: () => controller.changeDate(-1),
          ),
          Expanded(
            child: Column(
              children: [
                Obx(() => Text(
                      controller.hijriDate.value,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: _getResponsiveFontSize(context, 16),
                        fontWeight: FontWeight.w600,
                      ),
                    )),
                const SizedBox(height: 2),
                Text(
                  DateFormat('d MMMM, yyyy')
                      .format(controller.selectedDate.value),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: _getResponsiveFontSize(context, 14),
                  ),
                )
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.chevron_right,
                color: TColors.primary,
                size: _getResponsiveFontSize(context, 32)),
            onPressed: () => controller.changeDate(1),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerList(BuildContext context, PrayerController controller) {
    final itemCount = controller.prayerTimes.length;
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableHeight = constraints.maxHeight;
        final itemHeight = availableHeight / itemCount;
        final verticalPadding = (itemHeight * 0.12).clamp(2.0, 10.0);

        return ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: itemCount,
          itemBuilder: (context, index) {
            final prayer = controller.prayerTimes[index];
            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                      vertical: verticalPadding, horizontal: 20),
                  child: Row(
                    children: [
                      TIconSvg.buildSvgPicture(src: prayer['icon']!),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          prayer['name']!,
                          style: TextStyle(
                            color: Colors.grey[800],
                            fontSize: _getResponsiveFontSize(context, 15),
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (prayer['adjusted'] == true) ...[
                        SvgPicture.asset(
                          'assets/icons/adjustedprayericon.svg',
                          height: _getResponsiveFontSize(context, 16),
                          width: _getResponsiveFontSize(context, 16),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        prayer['time']!,
                        style: TextStyle(
                          color: Colors.grey[800],
                          fontSize: _getResponsiveFontSize(context, 15),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                    height: 1, color: Colors.grey[300], width: double.infinity),
              ],
            );
          },
        );
      },
    );
  }
}
