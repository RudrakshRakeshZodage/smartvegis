import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:smartvegis/utils/product_utils.dart';
import '../../services/prediction_service.dart';

class FairPriceCheckScreen extends StatefulWidget {
  const FairPriceCheckScreen({super.key});

  @override
  State<FairPriceCheckScreen> createState() => _FairPriceCheckScreenState();
}

class _FairPriceCheckScreenState extends State<FairPriceCheckScreen> {
  String _selectedCategory = 'Vegetables';
  double _priceToCheck = 0.0;
  double _demand = 5.0; 
  bool _isSeason = true; // New Input
  String _urgency = 'Medium'; // New Input: Low, Medium, High
  
  bool _isAnalyzing = false;
  double? _fairPrice;
  
  // For the chart
  List<FlSpot> _chartData = [];

  final _priceController = TextEditingController();
  final _nameController = TextEditingController();

  void _checkPrice() async {
    final inputPrice = double.tryParse(_priceController.text);
    if (inputPrice == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter a valid price")));
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _priceToCheck = inputPrice;
    });

    final predictionService = Provider.of<PredictionService>(context, listen: false);
    final categoryIndex = {'Vegetables': 0.0, 'Fruits': 1.0, 'Organic': 2.0, 'Spices': 3.0}[_selectedCategory] ?? 0.0;
    
    // 1. Get Base AI Prediction
    final inputData = [categoryIndex, _demand, 8.0, inputPrice];
    double baseResult = await predictionService.predictPrice(inputData);

    // 2. Apply Seasonality
    double refinedResult = predictionService.applySeasonality(baseResult, _isSeason);

    _chartData = List.generate(7, (index) => FlSpot(index.toDouble(), refinedResult * (0.9 + (index * 0.03))));

    setState(() {
      _fairPrice = refinedResult;
      _isAnalyzing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Fair Price Checker", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            FadeInDown(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF2E7D32), Color(0xFF66BB6A)]),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.psychology, color: Colors.white, size: 40),
                    const SizedBox(width: 15),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Smart Price Analysis", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          Text("AI considers Season, Demand & Your Urgency.", style: TextStyle(color: Colors.white70, fontSize: 13)),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50], 
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey[200]!)
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   const Text("1. Product Info", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                   const SizedBox(height: 15),
                   
                   // Dynamic Image Preview
                   Center(
                     child: AnimatedContainer(
                       duration: const Duration(milliseconds: 300),
                       height: _nameController.text.isNotEmpty ? 120 : 0,
                       width: 120,
                       margin: const EdgeInsets.only(bottom: 15),
                       decoration: BoxDecoration(
                         borderRadius: BorderRadius.circular(15),
                         image: DecorationImage(
                           image: NetworkImage(ProductUtils.getProductImage(_nameController.text)),
                           fit: BoxFit.cover,
                         ),
                         boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
                       ),
                     ),
                   ),

                   TextField(
                      controller: _nameController,
                      decoration: _inputDecoration("Product Name (e.g. Tomato)").copyWith(
                        prefixIcon: const Icon(Icons.shopping_bag, color: Colors.green),
                      ),
                      onChanged: (val) => setState(() {}), // Trigger rebuild for image update
                   ),
                   const SizedBox(height: 10),

                   DropdownButtonFormField<String>(
                     value: _selectedCategory,
                     decoration: _inputDecoration("Category"),
                     items: ['Vegetables', 'Fruits', 'Organic', 'Spices'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                     onChanged: (v) => setState(() => _selectedCategory = v!),
                   ),
                   const SizedBox(height: 10),
                   TextField(
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration("Price you saw (₹)").copyWith(prefixIcon: const Icon(Icons.currency_rupee, color: Colors.green)),
                   ),
                ],
              ),
            ),
            
            const SizedBox(height: 15),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50], 
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey[200]!)
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   const Text("2. Market Factors", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                   const SizedBox(height: 15),
                   SwitchListTile(
                     title: const Text("Is it in Season?", style: TextStyle(fontWeight: FontWeight.w600)),
                     subtitle: Text(_isSeason ? "Yes (Cheaper)" : "No (Expensive)", style: TextStyle(color: _isSeason ? Colors.green : Colors.orange)),
                     value: _isSeason,
                     activeColor: Colors.green,
                     contentPadding: EdgeInsets.zero,
                     onChanged: (v) => setState(() => _isSeason = v),
                   ),
                   const Divider(),
                   const Text("Demand Level", style: TextStyle(fontWeight: FontWeight.w500)),
                   Slider(
                      value: _demand,
                      min: 1, max: 10,
                      label: _demand.round().toString(),
                      activeColor: Colors.green,
                      onChanged: (v) => setState(() => _demand = v),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 15),
            
            Container(
               padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50], 
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey[200]!)
              ),
              child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                    const Text("3. Your Urgency", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: ['Low', 'Medium', 'High'].map((level) {
                        final isSelected = _urgency == level;
                        return ChoiceChip(
                          label: Text(level),
                          selected: isSelected,
                          selectedColor: Colors.green,
                          labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
                          onSelected: (selected) {
                            if (selected) setState(() => _urgency = level);
                          },
                        );
                      }).toList(),
                    ),
                 ],
              ),
            ),

            const SizedBox(height: 30),
            
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isAnalyzing ? null : _checkPrice,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: _isAnalyzing 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Check Fairness", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            
            if (_fairPrice != null) ...[
              const SizedBox(height: 40),
              FadeInUp(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey[200]!),
                    boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)],
                  ),
                  child: Column(
                    children: [
                      const Text("AI VERDICT", style: TextStyle(color: Colors.grey, letterSpacing: 1.5, fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text(
                        "${_nameController.text.isEmpty ? 'Product' : _nameController.text} is ${_getVerdict(_priceToCheck, _fairPrice!, _urgency)}", 
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _getVerdictColor(_priceToCheck, _fairPrice!, _urgency)),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 5),
                      Text("Reasonable Price: ₹${_fairPrice!.toStringAsFixed(2)}", style: const TextStyle(fontSize: 16)),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 100,
                        child: LineChart(
                          LineChartData(
                            gridData: const FlGridData(show: false),
                            titlesData: const FlTitlesData(show: false),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: _chartData,
                                isCurved: true,
                                color: Colors.green,
                                barWidth: 3,
                                dotData: const FlDotData(show: false),
                                belowBarData: BarAreaData(show: true, color: Colors.green.withOpacity(0.1)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getVerdict(double input, double predicted, String urgency) {
    double diff = input - predicted; // +ve means input > predicted (Expensive)
    
    // Adjust tolerance based on urgency
    // Low Urgency: Strict fairness.
    // High Urgency: Willing to pay more.
    double tolerance = 5.0;
    if (urgency == 'High') tolerance = 15.0; // Can pay 15rs extra if urgent
    if (urgency == 'Medium') tolerance = 10.0;

    if (diff > tolerance + 5) return "Overpriced! ❌";
    if (diff > tolerance) return "Expensive";
    if (diff >= -5 && diff <= tolerance) return "Fair Price ✅";
    return "Great Deal! 🔥";
  }

  Color _getVerdictColor(double input, double predicted, String urgency) {
    String verdict = _getVerdict(input, predicted, urgency);
    if (verdict.contains("Overpriced")) return Colors.red;
    if (verdict.contains("Fair") || verdict.contains("Great")) return Colors.green;
    return Colors.orange;
  }
  
  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
    );
  }
}
