import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streammatch/features/auth/widgets/auth_widgets.dart';
import 'package:streammatch/data/dummy/sample_data.dart';

void main() {
  testWidgets('AuthTextField renders label and hint', (WidgetTester tester) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AuthTextField(
            controller: controller,
            label: 'Email',
            hint: 'Masukkan email',
            icon: Icons.email_outlined,
          ),
        ),
      ),
    );
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Masukkan email'), findsOneWidget);
  });

  test('SampleData moods not empty', () {
    expect(SampleData.moods.isNotEmpty, true);
    expect(SampleData.moods.length, 6);
  });
}
