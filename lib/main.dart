import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Allow both orientations
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(const VangtiChaiApp());
}

// ─────────────────────────────────────────────────────────────────────────────
// App Root
// ─────────────────────────────────────────────────────────────────────────────

class VangtiChaiApp extends StatelessWidget {
  const VangtiChaiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VangtiChai',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF006A4E), // Bangladesh green
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const VangtiChaiScreen(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Main Screen (StatefulWidget — state persists across orientation changes)
// ─────────────────────────────────────────────────────────────────────────────

class VangtiChaiScreen extends StatefulWidget {
  const VangtiChaiScreen({super.key});

  @override
  State<VangtiChaiScreen> createState() => _VangtiChaiScreenState();
}

class _VangtiChaiScreenState extends State<VangtiChaiScreen> {
  /// The currently entered amount (persists through orientation changes
  /// automatically because Flutter keeps State alive on rebuild).
  int _amount = 0;

  /// Taka note denominations in descending order.
  static const List<int> _denominations = [1000, 500, 200, 100, 50, 20, 10, 5, 2, 1];

  /// Greedy breakdown of [_amount] into Taka notes.
  Map<int, int> get _change {
    final result = <int, int>{};
    int remaining = _amount;
    for (final denom in _denominations) {
      result[denom] = remaining ~/ denom;
      remaining %= denom;
    }
    return result;
  }

  void _onDigitPressed(int digit) {
    setState(() {
      if (_amount > 9999999) return; // prevent overflow
      _amount = _amount * 10 + digit;
    });
  }

  void _onClear() {
    setState(() {
      _amount = 0;
    });
  }

  void _onBackspace() {
    setState(() {
      _amount = _amount ~/ 10;
    });
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final isLandscape = mq.orientation == Orientation.landscape;
    // Tablets: shortest side >= 600dp (Nexus 10 is 800dp shortest side)
    final isTablet = mq.size.shortestSide >= 600;
    final change = _change; // compute once per build

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'VangtiChai',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
        backgroundColor: const Color(0xFF006A4E),
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            // ── Amount display ──────────────────────────────────────
            _AmountDisplay(amount: _amount, isTablet: isTablet),

            // ── Change table  |  Numeric keypad ────────────────────
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Left: change table
                  Expanded(
                    flex: isLandscape ? 5 : 4,
                    child: _ChangeTable(
                      change: change,
                      denominations: _denominations,
                      twoColumn: isLandscape, // landscape → 2 sub-columns
                      isTablet: isTablet,
                    ),
                  ),

                  // Divider
                  VerticalDivider(
                    width: 1.5,
                    thickness: 1.5,
                    color: Colors.grey.shade300,
                  ),

                  // Right: numeric keypad
                  Expanded(
                    flex: isLandscape ? 6 : 5,
                    child: _NumericKeypad(
                      onDigit: _onDigitPressed,
                      onClear: _onClear,
                      onBackspace: _onBackspace,
                      // Portrait → 3 columns; Landscape → 4 columns
                      columns: isLandscape ? 4 : 3,
                      isTablet: isTablet,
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
}

// ─────────────────────────────────────────────────────────────────────────────
// Amount Display
// ─────────────────────────────────────────────────────────────────────────────

class _AmountDisplay extends StatelessWidget {
  final int amount;
  final bool isTablet;

  const _AmountDisplay({required this.amount, required this.isTablet});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 24 : 16,
        vertical: isTablet ? 18 : 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300, width: 1.5),
        ),
      ),
      child: Text(
        '৳ $amount',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: isTablet ? 32 : 24,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF006A4E),
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Change Table
// ─────────────────────────────────────────────────────────────────────────────

class _ChangeTable extends StatelessWidget {
  final Map<int, int> change;
  final List<int> denominations;
  final bool twoColumn;
  final bool isTablet;

  const _ChangeTable({
    required this.change,
    required this.denominations,
    required this.twoColumn,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    final fontSize = isTablet ? 19.0 : 14.5;
    final padding = isTablet ? 14.0 : 8.0;

    if (twoColumn) {
      // Landscape: split into two equal sub-columns to save vertical space.
      // [500, 100, 50, 20]  |  [10, 5, 2, 1]
      final half = denominations.length ~/ 2;
      return Padding(
        padding: EdgeInsets.all(padding),
        child: Row(
          children: [
            Expanded(
              child: _DenomColumn(
                denoms: denominations.sublist(0, half),
                change: change,
                fontSize: fontSize,
              ),
            ),
            Expanded(
              child: _DenomColumn(
                denoms: denominations.sublist(half),
                change: change,
                fontSize: fontSize,
              ),
            ),
          ],
        ),
      );
    }

    // Portrait: single full-height column
    return Padding(
      padding: EdgeInsets.all(padding),
      child: _DenomColumn(
        denoms: denominations,
        change: change,
        fontSize: fontSize,
      ),
    );
  }
}

/// Renders a vertical list of denomination rows evenly spaced.
class _DenomColumn extends StatelessWidget {
  final List<int> denoms;
  final Map<int, int> change;
  final double fontSize;

  const _DenomColumn({
    required this.denoms,
    required this.change,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: denoms.map((d) {
        final count = change[d] ?? 0;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$d:',
                style: TextStyle(
                  fontSize: fontSize,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.bold,
                  // Highlight non-zero counts in app's green
                  color: count > 0
                      ? const Color(0xFF006A4E)
                      : Colors.grey.shade400,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Numeric Keypad
// ─────────────────────────────────────────────────────────────────────────────

class _NumericKeypad extends StatelessWidget {
  final void Function(int digit) onDigit;
  final VoidCallback onClear;
  final VoidCallback onBackspace;
  final int columns; // 3 (portrait) or 4 (landscape)
  final bool isTablet;

  const _NumericKeypad({
    required this.onDigit,
    required this.onClear,
    required this.onBackspace,
    required this.columns,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    final fontSize = isTablet ? 22.0 : 16.0;
    final padding = isTablet ? 7.0 : 4.0;

    return Padding(
      padding: EdgeInsets.all(padding),
      child: columns == 4
          ? _buildFourColumn(fontSize, padding)
          : _buildThreeColumn(fontSize, padding),
    );
  }

  // ── Portrait keypad (3 columns) ─────────────────────────────────────────
  //  1 | 2 | 3
  //  4 | 5 | 6
  //  7 | 8 | 9
  //  ⌫ | 0 | CLEAR
  Widget _buildThreeColumn(double fs, double pad) {
    return Column(
      children: [
        _row([
          _key('1', () => onDigit(1), fs, pad),
          _key('2', () => onDigit(2), fs, pad),
          _key('3', () => onDigit(3), fs, pad),
        ]),
        _row([
          _key('4', () => onDigit(4), fs, pad),
          _key('5', () => onDigit(5), fs, pad),
          _key('6', () => onDigit(6), fs, pad),
        ]),
        _row([
          _key('7', () => onDigit(7), fs, pad),
          _key('8', () => onDigit(8), fs, pad),
          _key('9', () => onDigit(9), fs, pad),
        ]),
        _row([
          _key('⌫', onBackspace, fs, pad, isClear: true),
          _key('0', () => onDigit(0), fs, pad),
          _key('CLEAR', onClear, fs, pad, isClear: true),
        ]),
      ],
    );
  }

  // ── Landscape keypad (4 columns) ────────────────────────────────────────
  //  1 | 2 | 3 | 4
  //  5 | 6 | 7 | 8
  //  9 | 0 | ⌫ | CLEAR
  Widget _buildFourColumn(double fs, double pad) {
    return Column(
      children: [
        _row([
          _key('1', () => onDigit(1), fs, pad),
          _key('2', () => onDigit(2), fs, pad),
          _key('3', () => onDigit(3), fs, pad),
          _key('4', () => onDigit(4), fs, pad),
        ]),
        _row([
          _key('5', () => onDigit(5), fs, pad),
          _key('6', () => onDigit(6), fs, pad),
          _key('7', () => onDigit(7), fs, pad),
          _key('8', () => onDigit(8), fs, pad),
        ]),
        _row([
          _key('9', () => onDigit(9), fs, pad),
          _key('0', () => onDigit(0), fs, pad),
          _key('⌫', onBackspace, fs, pad, isClear: true),
          _key('CLEAR', onClear, fs, pad, isClear: true),
        ]),
      ],
    );
  }

  /// Wraps a list of key widgets in an Expanded row.
  Widget _row(List<Widget> keys) {
    return Expanded(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: keys),
    );
  }

  /// A single key button.
  Widget _key(
    String label,
    VoidCallback onTap,
    double fontSize,
    double padding, {
    int flex = 1,
    bool isClear = false,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.zero,
            backgroundColor: isClear ? const Color(0xFFFFEBEE) : Colors.white,
            foregroundColor:
                isClear ? const Color(0xFFB71C1C) : Colors.black87,
            side: BorderSide(
              color: isClear ? const Color(0xFFEF9A9A) : Colors.grey.shade300,
              width: 1.2,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            elevation: 2,
            shadowColor: Colors.black26,
          ),
          child: Text(
            label,
            style: TextStyle(
              // Slightly smaller font for CLEAR to avoid overflow
              fontSize: isClear ? fontSize * 0.75 : fontSize,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
