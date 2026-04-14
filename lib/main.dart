import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calcolatrice',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        scaffoldBackgroundColor: const Color(0xFFF7F1E8),
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _display = '0';
  double? _firstValue;
  String? _operator;
  bool _shouldClearDisplay = false;
  final List<String> _history = [];

  void _onNumberTap(String value) {
    setState(() {
      if (_display == 'Errore' || _display == '0' || _shouldClearDisplay) {
        _display = value;
        _shouldClearDisplay = false;
        return;
      }

      _display += value;
    });
  }

  void _onDecimalTap() {
    setState(() {
      if (_display == 'Errore' || _shouldClearDisplay) {
        _display = '0.';
        _shouldClearDisplay = false;
        return;
      }

      if (_display.contains('.')) {
        return;
      }

      _display += '.';
    });
  }

  void _onOperatorTap(String operator) {
    if (_display == 'Errore') {
      return;
    }

    setState(() {
      if (_operator != null && !_shouldClearDisplay) {
        final didCalculate = _resolveOperation();
        if (!didCalculate) {
          return;
        }
      }

      _firstValue = double.tryParse(_display);
      _operator = operator;
      _shouldClearDisplay = true;
    });
  }

  void _clear() {
    setState(() {
      _display = '0';
      _firstValue = null;
      _operator = null;
      _shouldClearDisplay = false;
      _history.clear();
    });
  }

  void _calculate() {
    setState(() {
      final didCalculate = _resolveOperation();
      if (!didCalculate) {
        return;
      }

      _firstValue = null;
      _operator = null;
      _shouldClearDisplay = true;
    });
  }

  bool _resolveOperation() {
    final secondValue = double.tryParse(_display);
    final firstValue = _firstValue;
    final operator = _operator;

    if (firstValue == null || secondValue == null || operator == null) {
      return false;
    }

    double result;
    switch (operator) {
      case '+':
        result = firstValue + secondValue;
        break;
      case '-':
        result = firstValue - secondValue;
        break;
      case '×':
        result = firstValue * secondValue;
        break;
      case '÷':
        if (secondValue == 0) {
          _display = 'Errore';
          _firstValue = null;
          _operator = null;
          _shouldClearDisplay = true;
          return false;
        }
        result = firstValue / secondValue;
        break;
      default:
        return false;
    }

    final firstValueText = _formatResult(firstValue);
    final secondValueText = _formatResult(secondValue);
    final resultText = _formatResult(result);

    _display = resultText;
    _firstValue = result;
    _shouldClearDisplay = true;
    _history.add('$firstValueText $operator $secondValueText = $resultText');
    return true;
  }

  String _formatResult(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }

    return value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calcolatrice'),
        centerTitle: true,
        backgroundColor: colorScheme.primaryContainer,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                flex: 2,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBF6),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: _history.isEmpty
                      ? Center(
                          child: Text(
                            'Nessuno storico',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(color: Colors.black45),
                          ),
                        )
                      : ListView.builder(
                          reverse: true,
                          itemCount: _history.length,
                          itemBuilder: (context, index) {
                            final historyItem =
                                _history[_history.length - 1 - index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text(
                                historyItem,
                                textAlign: TextAlign.right,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(color: Colors.black54),
                              ),
                            );
                          },
                        ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        _operator == null
                            ? ''
                            : '${_formatResult(_firstValue ?? 0)} $_operator',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: Colors.black54),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _display,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.displayMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                _CalculatorButton(
                                  label: '7',
                                  onTap: () => _onNumberTap('7'),
                                ),
                                _CalculatorButton(
                                  label: '8',
                                  onTap: () => _onNumberTap('8'),
                                ),
                                _CalculatorButton(
                                  label: '9',
                                  onTap: () => _onNumberTap('9'),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                _CalculatorButton(
                                  label: '4',
                                  onTap: () => _onNumberTap('4'),
                                ),
                                _CalculatorButton(
                                  label: '5',
                                  onTap: () => _onNumberTap('5'),
                                ),
                                _CalculatorButton(
                                  label: '6',
                                  onTap: () => _onNumberTap('6'),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                _CalculatorButton(
                                  label: '1',
                                  onTap: () => _onNumberTap('1'),
                                ),
                                _CalculatorButton(
                                  label: '2',
                                  onTap: () => _onNumberTap('2'),
                                ),
                                _CalculatorButton(
                                  label: '3',
                                  onTap: () => _onNumberTap('3'),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                _CalculatorButton(
                                  label: 'C',
                                  accentColor: colorScheme.errorContainer,
                                  textColor: colorScheme.onErrorContainer,
                                  onTap: _clear,
                                ),
                                _CalculatorButton(
                                  label: '0',
                                  onTap: () => _onNumberTap('0'),
                                ),
                                _CalculatorButton(
                                  label: '.',
                                  onTap: _onDecimalTap,
                                ),
                                _CalculatorButton(
                                  label: '=',
                                  accentColor: colorScheme.primary,
                                  textColor: colorScheme.onPrimary,
                                  onTap: _calculate,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          _CalculatorButton(
                            label: '÷',
                            isOperator: true,
                            onTap: () => _onOperatorTap('÷'),
                          ),
                          _CalculatorButton(
                            label: '×',
                            isOperator: true,
                            onTap: () => _onOperatorTap('×'),
                          ),
                          _CalculatorButton(
                            label: '-',
                            isOperator: true,
                            onTap: () => _onOperatorTap('-'),
                          ),
                          _CalculatorButton(
                            label: '+',
                            isOperator: true,
                            onTap: () => _onOperatorTap('+'),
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
      ),
    );
  }
}

class _CalculatorButton extends StatelessWidget {
  const _CalculatorButton({
    required this.label,
    required this.onTap,
    this.isOperator = false,
    this.accentColor,
    this.textColor,
  });

  final String label;
  final VoidCallback onTap;
  final bool isOperator;
  final Color? accentColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final backgroundColor =
        accentColor ??
        (isOperator ? colorScheme.secondaryContainer : Colors.white);
    final foregroundColor =
        textColor ??
        (isOperator ? colorScheme.onSecondaryContainer : Colors.black87);

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Material(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: onTap,
            child: Center(
              child: Text(
                label,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: foregroundColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
