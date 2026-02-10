import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:math_expressions/math_expressions.dart';

class MiniCalculator extends StatefulWidget {
  const MiniCalculator({Key? key}) : super(key: key);

  @override
  State<MiniCalculator> createState() => _MiniCalculatorState();
}

class _MiniCalculatorState extends State<MiniCalculator> {
  String _expression = '';
  String _result = '0';

  void _onPressed(String text) {
    setState(() {
      if (text == 'C') {
        _expression = '';
        _result = '0';
      } else if (text == '=') {
        try {
          Parser p = Parser();
          Expression exp = p.parse(_expression.replaceAll('x', '*'));
          ContextModel cm = ContextModel();
          double eval = exp.evaluate(EvaluationType.REAL, cm);

          // Format result: remove decimal if it's .0
          if (eval == eval.toInt()) {
            _result = eval.toInt().toString();
          } else {
            _result = eval.toStringAsFixed(2);
          }
          _expression = _result;
        } catch (e) {
          _result = 'Error';
        }
      } else {
        // Prevent multiple operators in a row
        if (_expression.isNotEmpty &&
            ['+', '-', 'x', '/'].contains(text) &&
            [
              '+',
              '-',
              'x',
              '/',
            ].contains(_expression[_expression.length - 1])) {
          _expression = _expression.substring(0, _expression.length - 1) + text;
        } else {
          _expression += text;
        }
      }
    });
  }

  Widget _buildButton(String text, {Color? color, Color? textColor}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          onPressed: () => _onPressed(text),
          style: ElevatedButton.styleFrom(
            backgroundColor: color ?? Theme.of(context).cardColor,
            foregroundColor:
                textColor ?? Theme.of(context).textTheme.bodyLarge?.color,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 20),
          ),
          child: Text(
            text,
            style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: theme.dividerColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.dividerColor.withOpacity(0.05)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _expression.isEmpty ? '0' : _expression,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: theme.hintColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _result,
                  style: GoogleFonts.outfit(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildButton('7'),
              _buildButton('8'),
              _buildButton('9'),
              _buildButton(
                '/',
                color: theme.colorScheme.primary.withOpacity(0.1),
                textColor: theme.colorScheme.primary,
              ),
            ],
          ),
          Row(
            children: [
              _buildButton('4'),
              _buildButton('5'),
              _buildButton('6'),
              _buildButton(
                'x',
                color: theme.colorScheme.primary.withOpacity(0.1),
                textColor: theme.colorScheme.primary,
              ),
            ],
          ),
          Row(
            children: [
              _buildButton('1'),
              _buildButton('2'),
              _buildButton('3'),
              _buildButton(
                '-',
                color: theme.colorScheme.primary.withOpacity(0.1),
                textColor: theme.colorScheme.primary,
              ),
            ],
          ),
          Row(
            children: [
              _buildButton(
                'C',
                color: Colors.orangeAccent.withOpacity(0.1),
                textColor: Colors.orangeAccent,
              ),
              _buildButton('0'),
              _buildButton(
                '=',
                color: theme.colorScheme.primary,
                textColor: Colors.white,
              ),
              _buildButton(
                '+',
                color: theme.colorScheme.primary.withOpacity(0.1),
                textColor: theme.colorScheme.primary,
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
