
import 'package:flutter/material.dart';
import 'package:muslim_calendar/app.dart';

void main() {
  runApp(App());
}



// import 'package:flutter/material.dart';
// import 'package:hijri/hijri_calendar.dart';
// import 'package:intl/intl.dart';
//
// void main() => runApp(MyApp());
//
// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(home: HijriCalendarGrid());
//   }
// }
//
// class HijriCalendarGrid extends StatefulWidget {
//   @override
//   State<HijriCalendarGrid> createState() => _HijriCalendarGridState();
// }
//
// class _HijriCalendarGridState extends State<HijriCalendarGrid> {
//   DateTime _focusedMonth = DateTime.now();
//
//   List<DateTime> _generateMonthDays(DateTime month) {
//     final firstDayOfMonth = DateTime(month.year, month.month, 1);
//     final lastDayOfMonth = DateTime(month.year, month.month + 1, 0);
//
//     int weekdayOffset = firstDayOfMonth.weekday % 7; // Make Sunday = 0
//     List<DateTime> days = [];
//
//     // Previous month padding
//     for (int i = 0; i < weekdayOffset; i++) {
//       days.add(firstDayOfMonth.subtract(Duration(days: weekdayOffset - i)));
//     }
//
//     // Current month days
//     for (int i = 0; i < lastDayOfMonth.day; i++) {
//       days.add(DateTime(month.year, month.month, i + 1));
//     }
//
//     // Next month padding
//     while (days.length % 7 != 0) {
//       days.add(days.last.add(Duration(days: 1)));
//     }
//
//     return days;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final today = DateTime.now();
//     final days = _generateMonthDays(_focusedMonth);
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(DateFormat.yMMMM().format(_focusedMonth)),
//         centerTitle: true,
//         actions: [
//           IconButton(
//             icon: Icon(Icons.arrow_back_ios),
//             onPressed: () => setState(() {
//               _focusedMonth =
//                   DateTime(_focusedMonth.year, _focusedMonth.month - 1);
//             }),
//           ),
//           IconButton(
//             icon: Icon(Icons.arrow_forward_ios),
//             onPressed: () => setState(() {
//               _focusedMonth =
//                   DateTime(_focusedMonth.year, _focusedMonth.month + 1);
//             }),
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           Row(
//             children: List.generate(7, (index) {
//               final weekdays = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
//               return Expanded(
//                 child: Center(
//                   child: Text(
//                     weekdays[index],
//                     style: TextStyle(fontWeight: FontWeight.bold),
//                   ),
//                 ),
//               );
//             }),
//           ),
//           SizedBox(height: 10),
//           Expanded(
//             child: GridView.builder(
//               itemCount: days.length,
//               gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 7,
//                 mainAxisSpacing: 8,
//                 crossAxisSpacing: 8,
//               ),
//               padding: EdgeInsets.symmetric(horizontal: 8),
//               itemBuilder: (context, index) {
//                 final day = days[index];
//                 final hijri = HijriCalendar.fromDate(day);
//                 final isToday = day.year == today.year &&
//                     day.month == today.month &&
//                     day.day == today.day;
//
//                 // Simulated events (you can fetch from API)
//                 final hasEvent =
//                     (day.day == 7 || day.day == 15 || day.day == 28);
//
//                 return Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Container(
//                       decoration: BoxDecoration(
//                         color: isToday ? Colors.teal : null,
//                         shape: BoxShape.rectangle,
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                       child: Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 2.5),
//                         child: Text(
//                           '${hijri.hDay}',
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.bold,
//                             color: isToday ? Colors.white : Colors.black,
//                           ),
//                         ),
//                       ),
//                     ),
//                     Text(
//                       '${day.day}',
//                       style: TextStyle(
//                         fontSize: 10,
//                         color: Colors.grey.shade700,
//                       ),
//                     ),
//                     if (hasEvent) SizedBox(height: 4),
//                     if (hasEvent)
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           _dot(Colors.purple),
//                           _dot(Colors.green),
//                           _dot(Colors.orange),
//                         ],
//                       )
//                   ],
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _dot(Color color) {
//     return Container(
//       margin: EdgeInsets.symmetric(horizontal: 1),
//       width: 5,
//       height: 5,
//       decoration: BoxDecoration(color: color, shape: BoxShape.circle),
//     );
//   }
// }
