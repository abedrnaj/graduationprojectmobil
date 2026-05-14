import 'package:flutter/material.dart';
import '../models/stone.dart';
import '../theme/app_theme.dart';
import '../localization/app_localization.dart';

class StoneCalculator extends StatefulWidget {
  final double pricePerMeter;
  final PriceType priceType;

  const StoneCalculator({
    super.key, 
    required this.pricePerMeter,
    this.priceType = PriceType.perMeter,
  });

  @override
  State<StoneCalculator> createState() => _StoneCalculatorState();
}

class _StoneCalculatorState extends State<StoneCalculator> {
  final _lengthController = TextEditingController();
  final _widthController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  double _totalArea = 0;
  double _wastageArea = 0;
  double _totalAreaWithWastage = 0;
  double _totalPrice = 0;
  double _wastagePercent = 10;
  int _quantity = 1;

  bool get _isPerPiece => widget.priceType == PriceType.perPiece;

  void _calculate() {
    if (_isPerPiece) {
      setState(() {
        _quantity = int.tryParse(_quantityController.text) ?? 1;
        _totalPrice = _quantity * widget.pricePerMeter;
      });
    } else {
      final length = double.tryParse(_lengthController.text) ?? 0;
      final width = double.tryParse(_widthController.text) ?? 0;
      setState(() {
        _totalArea = length * width;
        _wastageArea = _totalArea * (_wastagePercent / 100);
        _totalAreaWithWastage = _totalArea + _wastageArea;
        _totalPrice = _totalAreaWithWastage * widget.pricePerMeter;
      });
    }
  }

  @override
  void dispose() {
    _lengthController.dispose();
    _widthController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryGold.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primaryGold.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calculate, color: Theme.of(context).primaryColor),
              const SizedBox(width: 12),
              Text(
                context.tr('area_price_calculator'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildInput(context, context.tr('length'), _lengthController),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInput(context, context.tr('width'), _widthController),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Wastage Slider
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDarkMode ? const Color(0xFF2D2D2D) : const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.warning_amber, color: Colors.orange, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          context.tr('wastage') ?? 'Wastage',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_wastagePercent.toInt()}%',
                        style: const TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: Colors.orange,
                    inactiveTrackColor: Colors.orange.withOpacity(0.2),
                    thumbColor: Colors.orange,
                    overlayColor: Colors.orange.withOpacity(0.1),
                  ),
                  child: Slider(
                    value: _wastagePercent,
                    min: 0,
                    max: 30,
                    divisions: 30,
                    onChanged: (value) {
                      setState(() {
                        _wastagePercent = value;
                      });
                      _calculate();
                    },
                  ),
                ),
                Text(
                  context.tr('wastage_hint') ?? 'Extra material for cutting & installation',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Cost Breakdown
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDarkMode ? const Color(0xFF2D2D2D) : const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _buildCostRow(
                  context,
                  context.tr('net_area') ?? 'Net Area',
                  '${_totalArea.toStringAsFixed(2)} m²',
                  Colors.grey,
                ),
                const SizedBox(height: 8),
                _buildCostRow(
                  context,
                  '${context.tr('wastage') ?? 'Wastage'} (${_wastagePercent.toInt()}%)',
                  '+ ${_wastageArea.toStringAsFixed(2)} m²',
                  Colors.orange,
                ),
                const Divider(height: 20),
                _buildCostRow(
                  context,
                  context.tr('total_area') ?? 'Total Area',
                  '${_totalAreaWithWastage.toStringAsFixed(2)} m²',
                  Theme.of(context).primaryColor,
                  isBold: true,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.primaryGold.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.attach_money, color: AppTheme.primaryGold),
                          Text(
                            context.tr('total_price') ?? 'Total Price',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '\$${_totalPrice.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.primaryGold,
                          fontWeight: FontWeight.bold,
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
    );
  }

  Widget _buildCostRow(BuildContext context, String label, String value, Color color, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: color,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: color,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildInput(BuildContext context, String label, TextEditingController controller) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).textTheme.bodyMedium?.color,
        )),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
          onChanged: (_) => _calculate(),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: isDarkMode ? AppTheme.darkBackground : const Color(0xFFEEEEEE),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResult(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
        )),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Theme.of(context).primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
