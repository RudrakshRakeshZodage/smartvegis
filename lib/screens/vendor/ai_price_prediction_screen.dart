import 'package:flutter/material.dart';
import '../../services/prediction_service.dart';
import 'package:provider/provider.dart';

class AiPricePredictionScreen extends StatefulWidget {
  const AiPricePredictionScreen({super.key});

  @override
  State<AiPricePredictionScreen> createState() => _AiPricePredictionScreenState();
}

class _AiPricePredictionScreenState extends State<AiPricePredictionScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Inputs
  String _selectedCategory = 'Vegetables';
  String _productName = '';
  double _competitorPrice = 30.0;
  double _demand = 5.0; // 1-10
  double _freshness = 8.0; // 1-10
  bool _isPeakSeason = false;

  double? _predictedPrice;
  bool _isLoading = false;

  void _predict() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      try {
        // Prepare inputs: [CategoryIndex, Seasonality(0/1), CompetitorPrice, Demand, Freshness]
        // Mapping category to simple index for model: Veg=0, Fruit=1, Organic=2
        double catIndex = _selectedCategory == 'Vegetables' ? 0.0 : (_selectedCategory == 'Fruits' ? 1.0 : 2.0);
        
        List<double> inputs = [
          catIndex,
          _isPeakSeason ? 1.0 : 0.0,
          _competitorPrice,
          _demand,
          _freshness
        ];

        final predictionService = Provider.of<PredictionService>(context, listen: false);
        final price = await predictionService.predictPrice(inputs);

        setState(() {
          _predictedPrice = price;
          _isLoading = false;
        });

      } catch (e) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("AI Price Predictor", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text("Use our TensorFlow Lite model to determine the optimal selling price based on market conditions.", style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                border: Border.all(color: Colors.grey[100]!),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: const InputDecoration(labelText: "Product Category", border: OutlineInputBorder()),
                      items: ['Vegetables', 'Fruits', 'Organic'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (v) => setState(() => _selectedCategory = v!),
                    ),
                    const SizedBox(height: 16),

                    // Product Name
                    TextFormField(
                      decoration: const InputDecoration(labelText: "Product Name", border: OutlineInputBorder(), hintText: "e.g. Potato, Onion"),
                      onChanged: (v) => _productName = v, // Currently used for metadata/analytics potentially
                    ),
                    const SizedBox(height: 16),

                    // Competitor Price
                    TextFormField(
                      initialValue: _competitorPrice.toString(),
                      decoration: const InputDecoration(labelText: "Competitor Price (₹)", border: OutlineInputBorder(), prefixText: "₹ "),
                      keyboardType: TextInputType.number,
                      onChanged: (v) => _competitorPrice = double.tryParse(v) ?? 0.0,
                    ),
                    const SizedBox(height: 20),

                    // Sliders
                    _buildSlider("Market Demand (1-10)", _demand, 1, 10, (v) => setState(() => _demand = v)),
                    const SizedBox(height: 16),
                    _buildSlider("Freshness Quality (1-10)", _freshness, 1, 10, (v) => setState(() => _freshness = v)),
                    const SizedBox(height: 16),

                    // Seasonality
                    SwitchListTile(
                      title: const Text("Is Peak Season?"),
                      subtitle: const Text("Enable if this item is currently in high seasonal demand"),
                      value: _isPeakSeason,
                      onChanged: (v) => setState(() => _isPeakSeason = v),
                      contentPadding: EdgeInsets.zero,
                    ),
                    const SizedBox(height: 24),

                    // Predict Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _predict,
                        icon: _isLoading 
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.auto_awesome),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF673AB7), foregroundColor: Colors.white),
                        label: Text(_isLoading ? "Analyzing..." : "Predict Optimal Price"),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (_predictedPrice != null) ...[
              const SizedBox(height: 24),
              FadeInUp(
                 child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF673AB7), Color(0xFF512DA8)]),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: const Color(0xFF673AB7).withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 8))],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Recommended Price", style: TextStyle(color: Colors.white70, fontSize: 14)),
                          SizedBox(height: 4),
                          Text("AI Analysis Complete", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                        child: Text("₹${_predictedPrice!.toStringAsFixed(0)}", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF673AB7))),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            
            const SizedBox(height: 20),
            Center(child: Text("Powered by SmartVegis AI Engine (TFLite)", style: TextStyle(color: Colors.grey[400], fontSize: 12))),
          ],
        ),
      ),
    );
  }

  Widget _buildSlider(String label, double value, double min, double max, ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(value.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: (max - min).toInt() * 2,
          activeColor: Colors.blue,
          label: value.toString(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

// Simple FadeIn Animation wrapper (since I don't want to import a whole package just for this one file if not needed, 
// but wait, I have 'animations' package. I'll just use a simple implicit animation or placeholder if simple)
// Actually I'll simple make a basic State Widget wrapper or just standard Container.
class FadeInUp extends StatefulWidget {
  final Widget child;
  const FadeInUp({super.key, required this.child});
  @override 
  State<FadeInUp> createState() => _FadeInUpState();
}
class _FadeInUpState extends State<FadeInUp> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset> _translate;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _opacity = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _translate = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _opacity, child: SlideTransition(position: _translate, child: widget.child));
  }
}
