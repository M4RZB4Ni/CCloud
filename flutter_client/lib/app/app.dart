import 'package:flutter/material.dart';

class CCloudApp extends StatelessWidget {
  const CCloudApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'CCloud',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Color(0xFF14121C),
        body: SafeArea(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cloud_rounded,
                      size: 52,
                      color: Color(0xFFD0BCFF),
                    ),
                    SizedBox(width: 12),
                    Text(
                      'CCloud',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
