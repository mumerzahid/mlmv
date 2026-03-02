// import 'package:flutter/material.dart';

// class NestedLines extends StatelessWidget {
//   final int depth;
//   final bool isLastResponse;
//   final List<bool> ancestorIsLastResponse;
//   final bool hasChildren;
//   final bool showNestedResponses;
//   final bool isReplying;

//   const NestedLines({
//     Key? key,
//     required this.depth,
//     required this.isLastResponse,
//     required this.ancestorIsLastResponse,
//     required this.hasChildren,
//     required this.showNestedResponses,
//     required this.isReplying,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         return Stack(
//           children: [
//             for (int i = 0; i <= depth; i++)
//               _buildVerticalLine(
//                 context,
//                 i * 32.0,
//                 lineDepth: i,
//                 maxHeight: constraints.maxHeight,
//               ),
//             Positioned(
//               left: 2 + depth * 32.0,
//               top: 27,
//               child: Container(
//                 width: 20,
//                 height: 2,
//                 color: Theme.of(context).dividerColor.withOpacity(0.3),
//               ),
//             ),
//             if (hasChildren)
//               Positioned(
//                 left: 32 + depth * 32.0,
//                 top: 24,
//                 bottom: 0,
//                 child: Container(
//                   width: 2,
//                   color: Theme.of(context).dividerColor.withOpacity(0.3),
//                 ),
//               ),
//             if (hasChildren && showNestedResponses)
//               Positioned(
//                 left: 52 + depth * 32.0,
//                 top: 30,
//                 bottom: 0,
//                 child: Container(
//                   width: 2,
//                   color: Theme.of(context).dividerColor.withOpacity(0.3),
//                 ),
//               ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildVerticalLine(
//     BuildContext context,
//     double left, {
//     required int lineDepth,
//     required double maxHeight,
//   }) {
//     if (lineDepth < ancestorIsLastResponse.length &&
//         ancestorIsLastResponse[lineDepth]) {
//       return const SizedBox.shrink();
//     }

//     final bottom = (lineDepth == depth && isLastResponse)
//         ? (isReplying ? 226.0 : 70.0)
//         : 0.0;

//     return Positioned(
//       left: left,
//       top: 0,
//       height: maxHeight - bottom,
//       child: Container(
//         width: 2,
//         color: Theme.of(context).dividerColor.withOpacity(0.3),
//       ),
//     );
//   }
// }
