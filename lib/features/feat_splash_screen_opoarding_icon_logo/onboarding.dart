import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_fonts.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/helpers/extensions.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class Onboarding extends StatefulWidget {
  const Onboarding({super.key});

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  final PageController controller = PageController();
  int index = 0;

  final List<OnboardingData> data = onboarding();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeDark.primaryColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: context.calcWidth(20)),
          child: Column(
            children: [
              SizedBox(
                height: context.calcHeight(300),
                width: double.infinity,
                child: PageView.builder(
                  controller: controller,
                  itemCount: data.length,
                  onPageChanged: (value) {
                    setState(() {
                      index = value;
                    });
                  },
                  itemBuilder: (context, i) {
                    return Image.asset(
                      data[i].imagePath ?? "",
                      fit: BoxFit.contain,
                    );
                  },
                ),
              ),

              SizedBox(height: context.calcHeight(25)),

              Text(
                data[index].title ?? "",
                textAlign: TextAlign.center,
                style: AppFonts.screenTitle(context),
              ),

              SizedBox(height: context.calcHeight(12)),

              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.calcWidth(20),
                ),
                child: Text(
                  data[index].descrebtion ?? "",
                  textAlign: TextAlign.center,
                  style: AppFonts.bodyText(context),
                ),
              ),

              /// بياخد باقي المساحة
              const Spacer(),

              SmoothPageIndicator(
                controller: controller,
                count: data.length,
                effect: ExpandingDotsEffect(
                  activeDotColor: AppThemeDark.focusAndButtonColor,
                  dotColor: AppThemeDark.textColor,
                  dotHeight: context.calcHeight(10),
                  dotWidth: context.calcWidth(10),
                  radius: 100,
                  spacing: context.calcWidth(10),
                ),
              ),

              SizedBox(height: context.calcHeight(25)),

              SizedBox(
                width: double.infinity,
                height: context.calcHeight(55),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppThemeDark.focusAndButtonColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    if (index < data.length - 1) {
                      controller.nextPage(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeInOut,
                      );
                    } else {
                      Navigator.pushReplacementNamed(context, "/login");
                    }
                  },
                  child: Text(
                    index < data.length - 1 ? "Next" : "Get Started",
                    style: AppFonts.buttonText(context),
                  ),
                ),
              ),

              SizedBox(height: context.calcHeight(20)),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingData {
  String? title;
  String? descrebtion;
  String? imagePath;

  OnboardingData({this.descrebtion, this.imagePath, this.title});
}

List<OnboardingData> onboarding() {
  return [
    OnboardingData(
      descrebtion:
          "If you have any problems with your car please contact us. We provide all vehicle services.",
      imagePath: "lib/core/assets/Header.png",
      title: "Have any Problems with your car?",
    ),
    OnboardingData(
      descrebtion:
          "Rent your favorite vehicle easily and quickly with our application.",
      imagePath: "lib/core/assets/Header _2.png",
      title: "Rent a Vehicle Easily Only Here!",
    ),
    OnboardingData(
      descrebtion:
          "Order original spare parts for your car with fast delivery.",
      imagePath: "lib/core/assets/Header _3.png",
      title: "Order Parts for your car",
    ),
  ];
}
