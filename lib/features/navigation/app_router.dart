// import 'package:go_router/go_router.dart';
// import 'package:medyscope/features/home/home_page.dart';
// import 'package:medyscope/features/medicine_search/presentation/pages/search_page.dart';
// import 'package:medyscope/features/medicine_search/presentation/pages/alternatives_page.dart';
// import 'package:medyscope/features/ocr_scanner/presentation/ocr_scanner_page.dart';
// import 'package:medyscope/features/chatbot/presentation/chatbot_page.dart';
// import 'package:medyscope/features/medicine_search/data/models/medicine.dart';
// import 'package:flutter/material.dart';


// class AppRouter {
//   static final GoRouter router = GoRouter(
//     initialLocation: '/',
//     routes: [
//       GoRoute(
//         path: '/',
//         name: 'home',
//         builder: (context, state) => const HomePage(),
//       ),

//       GoRoute(
//         path: '/search',
//         name: 'search',
//         builder: (context, state) => const SearchPage(),
//       ),

//       GoRoute(
//         path: '/alternatives',
//         name: 'alternatives',
//         builder: (context, state) {
//           // Safely cast state.extra to Medicine
//           final medicine = state.extra as Medicine?;

//           // Handle case where medicine wasn't passed
//           if (medicine == null) {
//             return const Scaffold(
//               body: Center(
//                 child: Text("No medicine information provided."),
//               ),
//             );
//           }

//           return AlternativesPage(medicine: medicine);
//         },
//       ),

//       GoRoute(
//         path: '/scanner',
//         name: 'scanner',
//         builder: (context, state) => const OCRScannerPage(),
//       ),

//       GoRoute(
//         path: '/chatbot',
//         name: 'chatbot',
//         builder: (context, state) => const ChatbotPage(),
//       ),
//     ],
//   );
// }
