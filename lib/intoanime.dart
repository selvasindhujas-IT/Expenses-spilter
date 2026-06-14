import 'package:splitsmart/homescreen.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'theme.dart';

class IntroFeaturesScreen extends StatefulWidget {
  const IntroFeaturesScreen({super.key});

  @override
  State<IntroFeaturesScreen> createState() => _IntroFeaturesScreenState();
}

class _IntroFeaturesScreenState extends State<IntroFeaturesScreen> {
  final PageController _controller = PageController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _lerp(double a, double b, double t) => a + (b - a) * t.clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    const double vanWidth = 280;
    const double vanHeight = 280;

    final double leftX = screenWidth * 0.05;
    final double centerX = (screenWidth - vanWidth) / 2;
    final double rightX = screenWidth - vanWidth - screenWidth * 0.05;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        bool? exit = await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            // backgroundColor: Colors.transparent,
            title: Text("Exit App"),
            content: Text(
              "Do you want to exit the App?",
              style: TextStyle(fontSize: 18),
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(
                  "No",
                  style: TextStyle(color: AppTheme.textDark),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  "Yes",
                  style: TextStyle(color: AppTheme.accentColor),
                ),
              ),
            ],
          ),
        );
        if (exit == true) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: Image.asset('assets/bg flutter.jpg', fit: BoxFit.cover),
              ),

              PageView(
                controller: _controller,
                children: [
                  _buildPage(
                    title: "Welcome to SplitSmart 💰",
                    subtitle:
                        "Easily split expenses with your friends during trips.",
                    animation: "assets/animation2.json",
                    hheight: 200,
                  ),
                  _buildPage(
                    title: "Track Your Spending",
                    subtitle:
                        "Keep track of every expense in one simple dashboard.",
                    animation: "assets/animation5.json",
                    hheight: 250,
                  ),
                  _buildPage(
                    title: "Stay Fair Always",
                    subtitle:
                        "Automatic calculations ensure everyone pays their share.",
                    animation: "assets/animation4.json",
                    hheight: 250,
                  ),
                ],
              ),

              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  double page = 0.0;
                  if (_controller.hasClients &&
                      _controller.position.haveDimensions) {
                    page = _controller.page ?? 0.0;
                  }

                  double x;
                  if (page <= 1.0) {
                    x = _lerp(leftX, centerX, page);
                  } else {
                    x = _lerp(centerX, rightX, page - 1.0);
                  }

                  return Positioned(
                    top: MediaQuery.of(context).size.height * 0.05,
                    left: x,
                    child: SizedBox(
                      width: vanWidth,
                      height: vanHeight,
                      child: Lottie.asset(
                        'assets/animation.json',
                        fit: BoxFit.cover,
                        repeat: true,
                        animate: true,
                      ),
                    ),
                  );
                },
              ),

              Positioned(
                bottom: 20,
                left: 0,
                right: 0,
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (index) {
                      return AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          double page = 0.0;
                          if (_controller.hasClients &&
                              _controller.position.haveDimensions) {
                            page = _controller.page ?? 0.0;
                          }
                          double distance = (page - index).abs();
                          double size =
                              8.0 + (1.0 - distance).clamp(0.0, 1.0) * 6.0;
                          double opacity = (1.0 - distance).clamp(0.4, 1.0);

                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: size,
                            height: 8,
                            decoration: BoxDecoration(
                              color: Colors.grey.withOpacity(opacity),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          );
                        },
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPage({
    required String title,
    required String subtitle,
    required String animation,
    required double hheight,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 250),
          Lottie.asset(
            animation,
            fit: BoxFit.fitHeight,
            height: hheight,
            repeat: true,
            animate: true,
          ),
          const SizedBox(height: 40),

          Text(
            subtitle,
            style: const TextStyle(fontSize: 18, color: Colors.black87),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const Homescreen()),
              );
            },

            child: Text("Skip"),
          ),
        ],
      ),
    );
  }
}
