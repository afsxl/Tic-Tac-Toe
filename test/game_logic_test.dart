import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lolxn_tic_tac_toe/Player/player.dart';
import 'package:lolxn_tic_tac_toe/Cpu/cpu.dart';

void main() {
  testWidgets('Player vs Player - Empty Diagonal Win Bug Fix', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Player()));

    Future<void> tapCell(int row, int col) async {
      final buttons = find.byType(TextButton);
      // The first 9 TextButtons are the board cells.
      // 0, 1, 2 (Row 0)
      // 3, 4, 5 (Row 1)
      // 6, 7, 8 (Row 2)
      await tester.tap(buttons.at(row * 3 + col));
      await tester.pump();
    }

    // 1. Player X plays (0, 1)
    await tapCell(0, 1);

    // 2. Player O plays (0, 2)
    await tapCell(0, 2);

    // 3. Player X plays (1, 0)
    await tapCell(1, 0);

    // 4. Player O plays (1, 2)
    await tapCell(1, 2);

    // 5. Player X plays (2, 0)
    await tapCell(2, 0);

    // Count is 5.
    // Board state:
    // . X O
    // X . O
    // X . .
    // Diagonals are empty.

    // Check for "O Won" dialog. Should NOT be present.
    expect(find.text("O Won"), findsNothing);
    expect(find.text("X Won"), findsNothing);

    // Continue playing to see if game proceeds correctly.
    // 6. Player O plays (2, 2) -> Wins Col 2: O, O, O
    // Wait, (0,2) is O. (1,2) is O. (2,2) will be O.
    await tapCell(2, 2);
    await tester.pump(const Duration(milliseconds: 600)); // Wait for dialog delay

    expect(find.text("O Won"), findsOneWidget);
  });

  testWidgets('CPU vs Player - Smoke Test', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Cpu()));

    // Verify initial state
    expect(find.text("X Turn"), findsOneWidget);

    // Player X plays (1, 1) - Center
    final buttons = find.byType(TextButton);
    await tester.tap(buttons.at(4));
    await tester.pump();

    // CPU should play after 1 second
    await tester.pump(const Duration(seconds: 1)); // Wait for CPU logic delay
    await tester.pump(); // Rebuild with CPU move

    // Verify CPU played 'O' somewhere
    // We can count 'O' texts on the screen.
    // The score "O" is a text. The board has "O"s.
    // Initially 1 "O" (Score label).
    // Now should be 2.
    // Note: The score label is "O (CPU)"

    final oTexts = find.text("O");
    // This finds exact "O".
    // Cells with "O" match.
    // Score label is "O (CPU)", so it might not match exact "O".
    // Let's check finding widgets with text "O".
    expect(oTexts, findsAtLeastNWidgets(1));
  });
}
