import 'package:flutter/material.dart';
import 'package:halaqa/features/quran/presentation/views/widgets/quran_index/quran_index_widget.dart';

class QuranView extends StatelessWidget {
  const QuranView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: QuranIndexWidget(),
      ),
    );
  }
}
