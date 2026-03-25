import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/widgets/common_card.dart';

class BroadcastInitiatedCard extends StatelessWidget {
  const BroadcastInitiatedCard({super.key});

  @override
  Widget build(BuildContext context) {
    return CommonCard(
      child: Text(
        "BROADCAST INITIATED: HOUSE FIRE. ALERTING 2 CONTACTS WITH FULL PLAN DETAILS.",
      ),
    );
  }
}
