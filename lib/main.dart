import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _display = '0';
  String _expression = '';
  double? _firstOperand;
  String? _operator;
  bool _shouldResetDisplay = false;

  static const List<List<String>> _rows = [
    ['C', '⌫', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '-'],
    ['1', '2', '3', '+'],
    ['0', '.', '='],
  ];

  void _onButtonPressed(String value) {
    setState(() {
      if (value == 'C') {
        _display = '0';
        _expression = '';
        _firstOperand = null;
        _operator = null;
        _shouldResetDisplay = false;
        return;
      }

      if (value == '⌫') {
        if (_shouldResetDisplay || _display.length <= 1 || _display == 'Error') {
          _display = '0';
          _shouldResetDisplay = false;
        } else {
          _display = _display.substring(0, _display.length - 1);
        }
        return;
      }

      if (value == '.') {
        if (_shouldResetDisplay || _display == 'Error') {
          _display = '0.';
          _shouldResetDisplay = false;
        } else if (!_display.contains('.')) {
          _display = '$_display.';
        }
        return;
      }

      if (_isOperator(value)) {
        final current = double.tryParse(_display);
        if (current == null) return;

        if (_firstOperand != null && _operator != null && !_shouldResetDisplay) {
          final result = _calculate(_firstOperand!, current, _operator!);
          if (result == null) {
            _display = 'Error';
            _expression = '';
            _firstOperand = null;
            _operator = null;
            _shouldResetDisplay = true;
            return;
          }
          _firstOperand = result;
          _display = _formatNumber(result);
        } else {
          _firstOperand = current;
        }

        _operator = value;
        _expression = '${_formatNumber(_firstOperand!)} $_operator';
        _shouldResetDisplay = true;
        return;
      }

      if (value == '=') {
        if (_firstOperand == null || _operator == null) return;
        final second = double.tryParse(_display);
        if (second == null) return;

        final result = _calculate(_firstOperand!, second, _operator!);
        _expression =
            '${_formatNumber(_firstOperand!)} $_operator ${_formatNumber(second)} =';
        if (result == null) {
          _display = 'Error';
        } else {
          _display = _formatNumber(result);
        }
        _firstOperand = null;
        _operator = null;
        _shouldResetDisplay = true;
        return;
      }

      // Digits 0-9
      if (_display == '0' || _shouldResetDisplay || _display == 'Error') {
        _display = value;
        _shouldResetDisplay = false;
      } else {
        _display += value;
      }
    });
  }

  bool _isOperator(String value) =>
      value == '+' || value == '-' || value == '×' || value == '÷';

  double? _calculate(double a, double b, String op) {
    switch (op) {
      case '+':
        return a + b;
      case '-':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        if (b == 0) return null;
        return a / b;
      default:
        return null;
    }
  }

  String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value
        .toStringAsFixed(8)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Calculator')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _expression,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _display,
                        maxLines: 1,
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: _rows.map((row) {
                    return Expanded(
                      child: Row(
                        children: row.map((label) {
                          final isEquals = label == '=';
                          final isOperator = _isOperator(label);
                          final isAction = label == 'C' || label == '⌫';

                          Color bgColor = colorScheme.surfaceContainerHighest;
                          Color fgColor = colorScheme.onSurface;

                          if (isEquals) {
                            bgColor = colorScheme.primary;
                            fgColor = colorScheme.onPrimary;
                          } else if (isOperator) {
                            bgColor = colorScheme.primaryContainer;
                            fgColor = colorScheme.onPrimaryContainer;
                          } else if (isAction) {
                            bgColor = colorScheme.secondaryContainer;
                            fgColor = colorScheme.onSecondaryContainer;
                          }

                          return Expanded(
                            flex: label == '0' ? 2 : 1,
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: bgColor,
                                  foregroundColor: fgColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                onPressed: () => _onButtonPressed(label),
                                child: Text(
                                  label,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}