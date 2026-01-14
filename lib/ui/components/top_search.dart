// import 'package:flutter/material.dart';
// import '../../utils/app_colors.dart';
//
// class TopSearch extends StatefulWidget {
//   final ValueChanged<String>? onChanged;
//   final bool isMobile;
//
//   const TopSearch({
//     Key? key,
//     this.onChanged,
//     this.isMobile = false,
//   }) : super(key: key);
//
//   @override
//   State<TopSearch> createState() => _TopSearchState();
// }
//
// class _TopSearchState extends State<TopSearch> {
//   final TextEditingController _controller = TextEditingController();
//   final FocusNode _focusNode = FocusNode();
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     _focusNode.dispose();
//     super.dispose();
//   }
//
//   void _clearSearch() {
//     _controller.clear();
//     widget.onChanged?.call('');
//     _focusNode.unfocus();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//
//     return Container(
//       height: 48,
//       decoration: BoxDecoration(
//         color: theme.cardColor.withOpacity(0.95),
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(
//           color: AppColors.borderLight.withOpacity(0.5),
//           width: 1,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.1),
//             blurRadius: 15,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           const SizedBox(width: 12),
//           Icon(
//             Icons.search_rounded,
//             color: AppColors.textMuted,
//             size: 20,
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: TextField(
//               controller: _controller,
//               focusNode: _focusNode,
//               onChanged: widget.onChanged,
//               style: theme.textTheme.bodyMedium?.copyWith(
//                 fontSize: 16,
//                 height: 1.2,
//               ),
//               decoration: InputDecoration(
//                 hintText: 'Lokerlarni qidirish...',
//                 hintStyle: theme.textTheme.bodyMedium?.copyWith(
//                   color: AppColors.textMuted,
//                   fontSize: 16,
//                 ),
//                 border: InputBorder.none,
//                 contentPadding: EdgeInsets.zero,
//                 isDense: true,
//               ),
//             ),
//           ),
//           if (_controller.text.isNotEmpty)
//             Padding(
//               padding: const EdgeInsets.only(right: 8),
//               child: IconButton(
//                 icon: Icon(
//                   Icons.close_rounded,
//                   color: AppColors.textMuted,
//                   size: 20,
//                 ),
//                 onPressed: _clearSearch,
//                 padding: EdgeInsets.zero,
//                 constraints: const BoxConstraints(
//                   minWidth: 36,
//                   minHeight: 36,
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }