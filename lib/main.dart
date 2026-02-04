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

  // ignore: unused_element
  bool _isOperator(String s) {
    return s == '+' || s == '-' || s == '×' || s == '÷' || s == '%';
  }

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
          // Números o porcentaje
          if (lastResult) {
            input = value;
            lastResult = false;
          } else {
            input += value;
          }
        }

        // Actualizar preview si es una expresión válida
        if (input.isNotEmpty && _isValidExpression()) {
          preview = _evaluate(input);
        } else {
          preview = '';
        }
      } catch (e, st) {
        debugPrint('onButtonPressed error: $e');
        debugPrint('$st');
        preview = 'Error';
      }
    });
  }

  bool _isValidExpression() {
    if (input.isEmpty) return false;

    // No permitir operadores al final
    final lastChar = input[input.length - 1];
    if (_isBasicOperator(lastChar) || lastChar == '.') {
      return false;
    }

    // Validar paréntesis balanceados
    final openCount = '('.allMatches(input).length;
    final closeCount = ')'.allMatches(input).length;
    if (closeCount > openCount) return false;

    // Validar que no haya dos operadores seguidos
    for (int i = 0; i < input.length - 1; i++) {
      if (_isBasicOperator(input[i]) && _isBasicOperator(input[i + 1])) {
        return false;
      }
    }

    return true;
  }

  void _handleDecimalPoint() {
    // Encontrar el último número
    final numbers = input.split(RegExp(r'[+\-×÷()]'));
    if (numbers.isNotEmpty) {
      final lastNumber = numbers.last;
      if (!lastNumber.contains('.')) {
        input += '.';
      }
    } else {
      input += '0.';
    }
    lastResult = false;
  }

  void _handleOperator(String operator) {
    if (input.isEmpty) {
      // Si no hay entrada, comenzar con 0
      input = '0$operator';
    } else {
      final lastChar = input[input.length - 1];
      if (_isBasicOperator(lastChar)) {
        // Reemplazar el último operador
        input = input.substring(0, input.length - 1) + operator;
      } else if (lastChar == '(' && operator != '-') {
        // No permitir operadores después de '(' excepto negativo
        return;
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
      // Insertar '('
      if (input.isEmpty ||
          _isBasicOperator(input[input.length - 1]) ||
          input[input.length - 1] == '(') {
        input += '(';
      } else {
        input += '×(';
      }
    } else if (open > close) {
      // Insertar ')' si hay '(' sin cerrar
      final lastChar = input[input.length - 1];
      if (!_isBasicOperator(lastChar) && lastChar != '(') {
        input += ')';
      }
    }
    lastResult = false;
  }

  String _evaluate(String expr) {
    if (expr.isEmpty) return '';

    try {
      // Validar expresión antes de evaluar
      if (!_isValidExpression()) return '';

      String parsed = expr
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('%', '/100');

      // Validar división por cero
      if (parsed.contains('/0') && !parsed.contains('/0.')) {
        return 'Error';
      }

      Parser p = Parser();
      Expression exp = p.parse(parsed);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);

      if (eval.isInfinite || eval.isNaN) {
        return 'Error';
      }

      // Formatear resultado
      if (eval == eval.roundToDouble()) {
        return eval.toInt().toString();
      }

      // Limitar decimales a 6
      String result = eval.toStringAsFixed(6);
      result = result.replaceAll(RegExp(r'0+$'), '');
      result = result.replaceAll(RegExp(r'\.$'), '');

      return result;
    } catch (e) {
      debugPrint('Evaluate error: $e');
      return 'Error';
    }
  }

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
    } else if (text == '%' ||
        text == '÷' ||
        text == '×' ||
        text == '-' ||
        text == '+') {
      background = const Color(0xFF6C43D8);
    } else {
      background = const Color(0xFF292244);
    }

    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;
    double diameter = isPortrait ? 80.0 : 65.0; // Reducido en horizontal

    double fontSize;
    if (text == '⌫' || text == '()' || text == 'AC') {
      fontSize = diameter * 0.22;
    } else {
      fontSize = diameter * 0.30;
    }

    Widget child;
    if (text == '⌫') {
      child = Icon(
        Icons.backspace_outlined,
        color: Colors.white,
        size: fontSize * 0.9,
      );
    } else {
      child = Text(
        text,
        style: TextStyle(
          fontSize: fontSize,
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      );
    }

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
          elevation: 2,
        ),
        child: child,
      ),
    );
  }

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
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontSize: isPortrait ? 32 : 12, // Tamaño dinámico
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.visible,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  preview.isEmpty || preview == 'Error' ? '' : '$preview',
                  style: TextStyle(
                    fontSize: isPortrait ? 22 : 18, // Tamaño dinámico
                    color: const Color(0xFFFF6DA7),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildButtonsGrid() {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonSize = (screenWidth - 32 - 24) / 4; // 32 padding, 24 spacing

    return Expanded(
      flex: 6,
      child: Container(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 8 + bottomPadding),
        child: Column(
          children: [
            // Fila 1
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildEqualSizeButton('AC', buttonSize),
                  _buildEqualSizeButton('()', buttonSize),
                  _buildEqualSizeButton('%', buttonSize),
                  _buildEqualSizeButton('÷', buttonSize),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Fila 2
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildEqualSizeButton('7', buttonSize),
                  _buildEqualSizeButton('8', buttonSize),
                  _buildEqualSizeButton('9', buttonSize),
                  _buildEqualSizeButton('×', buttonSize),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Fila 3
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildEqualSizeButton('4', buttonSize),
                  _buildEqualSizeButton('5', buttonSize),
                  _buildEqualSizeButton('6', buttonSize),
                  _buildEqualSizeButton('-', buttonSize),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Fila 4
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildEqualSizeButton('1', buttonSize),
                  _buildEqualSizeButton('2', buttonSize),
                  _buildEqualSizeButton('3', buttonSize),
                  _buildEqualSizeButton('+', buttonSize),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Fila 5 - Todos del mismo tamaño
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildEqualSizeButton('0', buttonSize),
                  _buildEqualSizeButton('.', buttonSize),
                  _buildEqualSizeButton('⌫', buttonSize),
                  _buildEqualSizeButton('=', buttonSize),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEqualSizeButton(String text, double size) {
    Color background;
    Color textColor = Colors.white;

    if (text == 'AC') {
      background = const Color(0xFF9BCBFF);
      textColor = Colors.black87;
    } else if (text == '=') {
      background = const Color(0xFFFF6DA7);
    } else if (text == '⌫') {
      background = const Color(0xFF2E185A);
    } else if (text == '%' ||
        text == '÷' ||
        text == '×' ||
        text == '-' ||
        text == '+') {
      background = const Color(0xFF6C43D8);
    } else {
      background = const Color(0xFF292244);
    }

    double fontSize;
    if (text == '⌫' || text == '()' || text == 'AC') {
      fontSize = size * 0.22;
    } else {
      fontSize = size * 0.30;
    }

    Widget child;
    if (text == '⌫') {
      child = Icon(
        Icons.backspace_outlined,
        color: Colors.white,
        size: fontSize * 0.9,
      );
    } else {
      child = Text(
        text,
        style: TextStyle(
          fontSize: fontSize,
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2.0),
      child: ElevatedButton(
        onPressed: () => onButtonPressed(text),
        style: ElevatedButton.styleFrom(
          shape: const CircleBorder(),
          padding: EdgeInsets.zero,
          backgroundColor: background,
          elevation: 2,
        ),
        child: child,
      ),
    );
  }

  Widget buildHorizontalLayout() {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return Expanded(
      flex: 6,
      child: Container(
        padding: EdgeInsets.fromLTRB(8, 8, 8, 8 + bottomPadding),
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
            final isPortrait = orientation == Orientation.portrait;
            return Column(
              children: [
                buildDisplay(flex: isPortrait ? 2 : 2),
                if (isPortrait) buildButtonsGrid() else buildHorizontalLayout(),
              ],
            );
          },
        ),
      ),
    );
  }
}
