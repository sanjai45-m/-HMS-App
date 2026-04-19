// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../login/login_screen.dart';
//
// class OnboardingScreen extends StatefulWidget {
//   const OnboardingScreen({Key? key}) : super(key: key);
//
//   @override
//   State<OnboardingScreen> createState() => _OnboardingScreenState();
// }
//
// class _OnboardingScreenState extends State<OnboardingScreen> {
//   final PageController _pageController = PageController();
//   int _pageIndex = 0;
//
//   final List<_OnboardPage> pages = const [
//     _OnboardPage(
//       imagePath: 'assets/images/onboarding1.png',
//       title: 'Optimize Your Operations, Effortlessly',
//       subtitle:
//       'Streamline your hotel management from top to bottom. Our suite of tools, from housekeeping coordination to dynamic pricing, ensures maximum efficiency and profitability for your entire business.',
//     ),
//     _OnboardPage(
//       imagePath: 'assets/images/onboarding2.png',
//       title: 'Manage Every Stay with Precision',
//       subtitle:
//       'From quick room transfers to a multi-room reservation, our system simplifies every guest interaction. Handle check-ins, check-outs, and service requests with a seamless, intuitive workflow.',
//     ),
//     _OnboardPage(
//       imagePath: 'assets/images/onboarding3.png',
//       title: 'Welcome to Your New Dashboard',
//       subtitle:
//       'Get a complete, real-time overview of your hotel\'s performance. Track check-ins, manage departures, and monitor revenue with powerful, easy-to-read metrics, all in one place.',
//     ),
//   ];
//
//   @override
//   void dispose() {
//     _pageController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _completeOnboardingAndGoToLogin() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool('seenOnboarding', true);
//
//     // Navigate to login (replace so user cannot come back)
//     Navigator.pushReplacement(
//       context,
//       MaterialPageRoute(builder: (context) => const LoginScreen()),
//     );
//   }
//
//   void _onContinue() {
//     if (_pageIndex < pages.length - 1) {
//       _pageController.animateToPage(
//         _pageIndex + 1,
//         duration: const Duration(milliseconds: 350),
//         curve: Curves.easeInOut,
//       );
//     } else {
//       // final page - mark onboarding as seen and navigate
//       _completeOnboardingAndGoToLogin();
//     }
//   }
//
//   void _onSkip() {
//     // mark as seen and navigate
//     _completeOnboardingAndGoToLogin();
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final width = MediaQuery.of(context).size.width;
//
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SafeArea(
//         minimum: const EdgeInsets.symmetric(vertical: 8.0),
//         child: Column(
//           children: [
//             // Top logo
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
//               child: Row(
//                 children: [
//                   // logo image - replace with your logo asset
//                   Image.asset(
//                     'assets/images/bg.png',
//                     height: 34,
//                     fit: BoxFit.contain,
//                   ),
//                   const Spacer(),
//                 ],
//               ),
//             ),
//
//             // PageView + image container
//             Expanded(
//               child: PageView.builder(
//                 controller: _pageController,
//                 itemCount: pages.length,
//                 onPageChanged: (i) => setState(() => _pageIndex = i),
//                 itemBuilder: (context, index) {
//                   final p = pages[index];
//                   return SingleChildScrollView(
//                     child: Column(
//                       children: [
//                         const SizedBox(height: 6),
//                         // image with rounded gradient border
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 20.0),
//                           child: _GradientImageFrame(
//                             child: ClipRRect(
//                               borderRadius: BorderRadius.circular(22),
//                               child: AspectRatio(
//                                 aspectRatio: 1.05,
//                                 child: Image.asset(
//                                   p.imagePath,
//                                   fit: BoxFit.cover,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//
//                         const SizedBox(height: 24),
//
//                         // dots indicator
//                         _DotsIndicator(
//                           count: pages.length,
//                           activeIndex: _pageIndex,
//                         ),
//
//                         const SizedBox(height: 22),
//
//                         // title
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 30.0),
//                           child: Text(
//                             p.title,
//                             textAlign: TextAlign.center,
//                             style: theme.textTheme.titleLarge?.copyWith(
//                               fontSize: 22,
//                               fontWeight: FontWeight.w800,
//                               color: Colors.black87,
//                             ),
//                           ),
//                         ),
//
//                         const SizedBox(height: 12),
//
//                         // subtitle
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 32.0),
//                           child: Text(
//                             p.subtitle,
//                             textAlign: TextAlign.center,
//                             style: theme.textTheme.bodyMedium?.copyWith(
//                               fontSize: 14.5,
//                               height: 1.6,
//                               color: Colors.grey[700],
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 32),
//                       ],
//                     ),
//                   );
//                 },
//               ),
//             ),
//
//             // Bottom controls
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12),
//               child: Column(
//                 children: [
//                   SizedBox(
//                     width: double.infinity,
//                     height: 52,
//                     child: ElevatedButton(
//                       onPressed: _onContinue,
//                       style: ElevatedButton.styleFrom(
//                         elevation: 0,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(14),
//                         ),
//                         backgroundColor: const Color(0xFF7F9E6E), // green pill
//                       ),
//                       child: Text(
//                         _pageIndex == pages.length - 1 ? 'Continue' : (_pageIndex == 0 ? 'Login' : 'Continue'),
//                         style: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ),
//
//                   const SizedBox(height: 8),
//
//                   // Skip
//                   TextButton(
//                     onPressed: _onSkip,
//                     child: const Text(
//                       'Skip',
//                       style: TextStyle(
//                         color: Colors.black87,
//                         fontSize: 15,
//                         decoration: TextDecoration.none,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 6),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _OnboardPage {
//   final String imagePath;
//   final String title;
//   final String subtitle;
//
//   const _OnboardPage({
//     required this.imagePath,
//     required this.title,
//     required this.subtitle,
//   });
// }
//
// class _GradientImageFrame extends StatelessWidget {
//   final Widget child;
//   const _GradientImageFrame({required this.child, Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     // This builds the rounded gradient border around the image.
//     return Container(
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(34),
//         gradient: LinearGradient(
//           begin: Alignment.topCenter,
//           end: Alignment.bottomCenter,
//           colors: [
//             const Color(0xFF92A97A).withOpacity(0.95),
//             const Color(0xFFB9C9A9).withOpacity(0.65),
//           ],
//         ),
//         boxShadow: const [
//           BoxShadow(
//             color: Color(0x14000000),
//             blurRadius: 10,
//             offset: Offset(0, 6),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(12.0), // white inner border
//         child: Container(
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(22),
//           ),
//           child: child,
//         ),
//       ),
//     );
//   }
// }
//
// class _DotsIndicator extends StatelessWidget {
//   final int count;
//   final int activeIndex;
//   const _DotsIndicator({
//     Key? key,
//     required this.count,
//     required this.activeIndex,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     // Build three dots with the middle one elongated when active (like your design)
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: List.generate(count, (i) {
//         final bool active = i == activeIndex;
//         return AnimatedContainer(
//           duration: const Duration(milliseconds: 250),
//           margin: const EdgeInsets.symmetric(horizontal: 6),
//           height: 8,
//           width: active ? 44 : 10,
//           decoration: BoxDecoration(
//             color: active ? const Color(0xFF7F9E6E) : const Color(0xFFDDE6D6),
//             borderRadius: BorderRadius.circular(8),
//           ),
//         );
//       }),
//     );
//   }
// }
