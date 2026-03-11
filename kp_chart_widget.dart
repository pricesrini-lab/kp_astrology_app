// kp_chart_widget.dart
import 'package:flutter/material.dart';

class KpChartWidget extends StatelessWidget {
  final Map<int, List<String>> signPlanets;
  final int lagnaSign;
  final Widget? centerContent;

  const KpChartWidget({
    super.key,
    required this.signPlanets,
    required this.lagnaSign,
    this.centerContent,
  });

  Widget _buildBox(int signIndex) {
    List<String> planets = signPlanets[signIndex] ?? [];

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.orange.shade400, width: 1),
        color: Colors.orange.shade50,
      ),
      child: Stack(
        children: [
          if (signIndex == lagnaSign)
            const Positioned(
              top: 2,
              left: 4,
              child: Text(
                'ல',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),

          Center(
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  planets.join('\n'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(List<Widget> children) {
    return Expanded(
      child: Row(
        children: children
            .map((c) => Expanded(child: c))
            .toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            Column(
              children: [
                _row([
                  _buildBox(11),
                  _buildBox(0),
                  _buildBox(1),
                  _buildBox(2),
                ]),
                _row([
                  _buildBox(10),
                  const SizedBox(),
                  const SizedBox(),
                  _buildBox(3),
                ]),
                _row([
                  _buildBox(9),
                  const SizedBox(),
                  const SizedBox(),
                  _buildBox(4),
                ]),
                _row([
                  _buildBox(8),
                  _buildBox(7),
                  _buildBox(6),
                  _buildBox(5),
                ]),
              ],
            ),

            if (centerContent != null)
              Center(
                child: SizedBox(
                  width: constraints.maxWidth * 0.5,
                  height: constraints.maxHeight * 0.5,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: centerContent,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}