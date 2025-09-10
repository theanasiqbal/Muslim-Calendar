// import 'package:flutter/material.dart';
// import '../../../utils/constants/colors.dart';

// class CustomToggleButton extends StatefulWidget {
//   final bool value;
//   final ValueChanged<bool> onChanged;

//   const CustomToggleButton({
//     super.key,
//     required this.value,
//     required this.onChanged,
//   });

//   @override
//   State<CustomToggleButton> createState() => _CustomToggleButtonState();
// }

// class _CustomToggleButtonState extends State<CustomToggleButton> {
//   late bool isOn;

//   @override
//   void initState() {
//     super.initState();
//     isOn = widget.value;
//   }

//   void _toggle() {
//     setState(() => isOn = !isOn);
//     widget.onChanged(isOn);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: _toggle,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 250),
//         width: 32,
//         height: 18,
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(14),
//           color: isOn ? TColors.primary : TColors.darkGrey.withOpacity(0.3),
//         ),
//         child: AnimatedAlign(
//           duration: const Duration(milliseconds: 250),
//           alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
//           child: Container(
//             margin: const EdgeInsets.symmetric(horizontal: 2.5),
//             width: 12,
//             height: 12,
//             decoration: const BoxDecoration(
//               shape: BoxShape.circle,
//               color: Colors.white,
//             ),
//             child: Center(
//               child: Container(
//                 width: 5,
//                 height: 5,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: isOn
//                       ? TColors.primary
//                       : TColors.darkGrey.withOpacity(0.6),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import '../../../utils/constants/colors.dart';

class CustomToggleButton extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged; // nullable to allow disabling

  const CustomToggleButton({
    super.key,
    required this.value,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 32,
        height: 18,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: value ? TColors.primary : TColors.darkGrey.withOpacity(0.3),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 250),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2.5),
            width: 12,
            height: 12,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: Center(
              child: Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: value
                      ? TColors.primary
                      : TColors.darkGrey.withOpacity(0.6),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
