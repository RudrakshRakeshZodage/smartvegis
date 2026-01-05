import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';
import '../../utils/product_utils.dart';
import 'package:cached_network_image/cached_network_image.dart';

class AddProductScreen extends StatefulWidget {
  final Map<String, dynamic>? product; // If null, add mode. If not, edit mode.
  final String? productId; // Needed for update
  
  const AddProductScreen({super.key, this.product, this.productId});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedProductName;
  late TextEditingController _priceController;
  late TextEditingController _unitController;
  late bool _isAvailable;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedProductName = widget.product?['name'];
    _priceController = TextEditingController(text: widget.product?['price']?.toString() ?? '');
    _unitController = TextEditingController(text: widget.product?['unit'] ?? 'kg');
    _isAvailable = widget.product?['availability'] ?? true;
  }

  @override
  void dispose() {
    _priceController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedProductName == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a product and fill all fields')));
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      final user = Provider.of<AuthService>(context, listen: false).currentUser;
      if (user == null) throw Exception('User not logged in');
      
      final productData = {
        'name': _selectedProductName,
        'price': double.parse(_priceController.text),
        'unit': _unitController.text,
        'availability': _isAvailable,
        'vendorId': user.uid,
        'imageUrl': ProductUtils.getProductImage(_selectedProductName!), 
        'lastUpdated': DateTime.now().toIso8601String(),
      };

      if (widget.productId != null) {
        await Provider.of<FirestoreService>(context, listen: false).updateProduct(widget.productId!, productData);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product Updated!')));
      } else {
        await Provider.of<FirestoreService>(context, listen: false).addProduct(productData);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product Added!')));
      }
      
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.productId != null ? 'Edit Product' : 'Add Item'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Icon Preview
              Center(
                child: Container(
                  width: 140, height: 140,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 5)),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      child: _selectedProductName != null 
                        ? CachedNetworkImage(
                            key: ValueKey(_selectedProductName),
                            imageUrl: ProductUtils.getProductImage(_selectedProductName!),
                            fit: BoxFit.cover,
                            width: 140, height: 140,
                            placeholder: (context, url) => Container(color: Colors.green[50], child: const Center(child: CircularProgressIndicator(strokeWidth: 2))),
                            errorWidget: (context, url, error) => Container(color: Colors.red[50], child: const Icon(Icons.broken_image, color: Colors.red)),
                          )
                        : Container(
                          key: const ValueKey('placeholder'),
                          color: Colors.green[50],
                          child: Icon(Icons.shopping_basket_outlined, size: 60, color: Colors.green[200]),
                        ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              const Text("Select Product", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedProductName,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                  prefixIcon: const Icon(Icons.eco, color: Colors.green),
                ),
                items: ProductUtils.productList.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (v) {
                  setState(() {
                    _selectedProductName = v;
                    if (v != null) {
                      _unitController.text = ProductUtils.getProductQuantity(v);
                    }
                  });
                },
                validator: (v) => v == null ? 'Please select a product' : null,
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Price", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _priceController,
                          decoration: InputDecoration(
                            hintText: "0.00",
                            prefixText: "₹ ",
                            filled: true,
                            fillColor: Colors.grey[100],
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (v) => v!.isEmpty ? 'Required' : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Unit", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _unitController,
                          decoration: InputDecoration(
                            hintText: "kg / bunch",
                            filled: true,
                            fillColor: Colors.grey[100],
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                          ),
                          validator: (v) => v!.isEmpty ? 'Required' : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
                ),
                child: SwitchListTile(
                  title: const Text('In Stock', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Is this item currently available?'),
                  activeColor: Colors.green,
                  value: _isAvailable,
                  onChanged: (v) => setState(() => _isAvailable = v),
                ),
              ),
              const SizedBox(height: 48),
              
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 5,
                    shadowColor: Colors.green.withOpacity(0.4),
                  ),
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : Text(widget.productId != null ? 'Update Item' : 'Add to Inventory', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  ),
);
  }

}
