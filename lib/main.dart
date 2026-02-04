import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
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
  String input = '';
  String preview = '';
  bool lastResult = false;

  final List<List<String>> buttonRows = [
    ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'],
    ['AC', '()', '%', '÷', '×', '-', '+', '.', '⌫', '='],
  ];

  bool _isBasicOperator(String s) {
    return s == '+' || s == '-' || s == '×' || s == '÷';
  }

  void onButtonPressed(String value) {
    setState(() {
      try {
        if (value == 'AC') {
          input = '';
          preview = '';
          lastResult = false;
        } else if (value == '⌫') {
          if (input.isNotEmpty) {
            input = input.substring(0, input.length - 1);
            lastResult = false;
          }
        } else if (value == '()') {
          _insertParenthesis();
        } else if (value == '=') {
          if (_isValidExpression()) {
            final eval = _evaluate(input);
            if (eval.isNotEmpty) {
              input = eval;
              preview = '';
              lastResult = true;
            }
          }
        } else if (value == '.') {
          _handleDecimalPoint();
        } else if (_isBasicOperator(value)) {
          _handleOperator(value);
        } else {
          if (lastResult) {
            input = value;
            lastResult = false;
          } else {
            input += value;
          }
        }

        if (input.isNotEmpty && _isValidExpression()) {
          preview = _evaluate(input);
        } else {
          preview = '';
        }
      } catch (e) {
        preview = 'Error';
      }
    });
  }

  bool _isValidExpression() {
    if (input.isEmpty) return false;
    final lastChar = input[input.length - 1];
    if (_isBasicOperator(lastChar) || lastChar == '.') return false;
    final openCount = '('.allMatches(input).length;
    final closeCount = ')'.allMatches(input).length;
    return closeCount <= openCount;
  }

  void _handleDecimalPoint() {
    final numbers = input.split(RegExp(r'[+\-×÷()]'));
    if (numbers.isNotEmpty) {
      final lastNumber = numbers.last;
      if (!lastNumber.contains('.')) input += '.';
    } else {
      input += '0.';
    }
    lastResult = false;
  }

  void _handleOperator(String operator) {
    if (input.isEmpty) {
      input = '0$operator';
    } else {
      final lastChar = input[input.length - 1];
      if (_isBasicOperator(lastChar)) {
        input = input.substring(0, input.length - 1) + operator;
      } else {
        input += operator;
      }
    }
    lastResult = false;
  }

  void _insertParenthesis() {
    final open = '('.allMatches(input).length;
    final close = ')'.allMatches(input).length;
    if (open == close) {
      if (input.isEmpty ||
          _isBasicOperator(input[input.length - 1]) ||
          input[input.length - 1] == '(') {
        input += '(';
      } else {
        input += '×(';
      }
    } else {
      final lastChar = input[input.length - 1];
      if (!_isBasicOperator(lastChar) && lastChar != '(') input += ')';
    }
    lastResult = false;
  }

  String _evaluate(String expr) {
    try {
      String parsed = expr
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('%', '/100');
      Parser p = Parser();
      Expression exp = p.parse(parsed);
      double eval = exp.evaluate(EvaluationType.REAL, ContextModel());
      if (eval == eval.roundToDouble()) return eval.toInt().toString();
      String result = eval.toStringAsFixed(6);
      result = result
          .replaceAll(RegExp(r'0+$'), '')
          .replaceAll(RegExp(r'\.$'), '');
      return result;
    } catch (e) {
      return 'Error';
    }
  }

  // --- BOTONES ---
  Widget buildButton(String text) {
    Color background;
    Color textColor = Colors.white;

    if (text == 'AC') {
      background = const Color(0xFF9BCBFF);
      textColor = Colors.black87;
    } else if (text == '=') {
      background = const Color(0xFFFF6DA7);
    } else if (text == '⌫') {
      background = const Color(0xFF2E185A);
    } else if (_isBasicOperator(text) || text == '%' || text == '()') {
      background = const Color(0xFF6C43D8);
    } else {
      background = const Color(0xFF292244);
    }

    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;
    double diameter = isPortrait ? 80.0 : 65.0;

    return Container(
      width: diameter,
      height: diameter,
      padding: const EdgeInsets.all(2.0),
      child: ElevatedButton(
        onPressed: () => onButtonPressed(text),
        style: ElevatedButton.styleFrom(
          shape: const CircleBorder(),
          padding: EdgeInsets.zero,
          backgroundColor: background,
        ),
        child: text == '⌫'
            ? Icon(
                Icons.backspace_outlined,
                color: Colors.white,
                size: diameter * 0.25,
              )
            : Text(
                text,
                style: TextStyle(
                  fontSize: diameter * 0.3,
                  color: textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  // --- DISEÑO ---
  Widget buildDisplay({required int flex}) {
    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;
    return Expanded(
      flex: flex,
      child: Container(
        color: const Color(0xFF0E0E1A),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Text(
                input.isEmpty ? '0' : input,
                style: TextStyle(
                  fontSize: isPortrait ? 32 : 18,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              preview.isEmpty || preview == 'Error' ? '' : preview,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: isPortrait ? 22 : 14,
                color: const Color(0xFFFF6DA7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildButtonsGrid() {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonSize = (screenWidth - 32 - 24) / 4;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Expanded(
      flex: 6,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 8 + bottomPadding),
        child: Column(
          children: [
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  buildButton('AC'),
                  buildButton('()'),
                  buildButton('%'),
                  buildButton('÷'),
                ],
              ),
            ),
            const SizedBox(height: 15),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  buildButton('7'),
                  buildButton('8'),
                  buildButton('9'),
                  buildButton('×'),
                ],
              ),
            ),
            const SizedBox(height: 15),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  buildButton('4'),
                  buildButton('5'),
                  buildButton('6'),
                  buildButton('-'),
                ],
              ),
            ),
            const SizedBox(height: 0),
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              buildButton('1'),
                              buildButton('2'),
                              buildButton('3'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              buildButton('0'),
                              buildButton('.'),
                              buildButton('⌫'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: buttonSize,
                    child: Column(
                      children: [
                        Expanded(child: buildButton('+')),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Container(
                            width: buttonSize,
                            padding: const EdgeInsets.all(2.0),
                            child: ElevatedButton(
                              onPressed: () => onButtonPressed('='),
                              style: ElevatedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    buttonSize / 3,
                                  ),
                                ),
                                backgroundColor: const Color(0xFFFF6DA7),
                                padding: EdgeInsets.zero,
                              ),
                              child: Text(
                                '=',
                                style: TextStyle(
                                  fontSize: buttonSize * 0.35,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildHorizontalLayout() {
    return Expanded(
      flex: 6,
      child: Container(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: buttonRows.map((row) {
            return Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: row.map((button) => buildButton(button)).toList(),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: OrientationBuilder(
          builder: (context, orientation) {
            return Column(
              children: [
                buildDisplay(flex: orientation == Orientation.portrait ? 2 : 2),
                if (orientation == Orientation.portrait)
                  buildButtonsGrid()
                else
                  buildHorizontalLayout(),
              ],
            );
          },
        ),
      ),
    );
  }
}
