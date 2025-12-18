import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import '../links/facebook_link_validator.dart';
import '../links/facebook_validation.dart';
import '../secondary_scripts/my_services_slots.dart';
import '../secondary_scripts/profile_picture.dart';
import '../secondary_scripts/profile_name.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';




class _DaysCountdownText extends StatefulWidget {


  final int initialDays;

  const _DaysCountdownText({required this.initialDays});

  @override
  __DaysCountdownTextState createState() => __DaysCountdownTextState();
}

class __DaysCountdownTextState extends State<_DaysCountdownText> {
  late int _remainingDays;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remainingDays = widget.initialDays;
    _startDailyCountdown();
  }

  void _startDailyCountdown() {
    // Calculate time until next midnight
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    final initialDelay = nextMidnight.difference(now);

    Timer(initialDelay, () {
      setState(() => _remainingDays--);
      // Update every 24 hours
      _timer = Timer.periodic(Duration(days: 1), (_) {
        if (_remainingDays > 0) {
          setState(() => _remainingDays--);
        } else {
          _timer?.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      '$_remainingDays',
      style: TextStyle(
        color: Color(0xFF6DFF88),
        fontSize: 17.0,
      ),
    );
  }
}