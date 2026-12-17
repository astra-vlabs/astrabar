import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'api_service.dart';

class SalesPage extends StatefulWidget {
  const SalesPage({super.key});

  @override
  _SalesPageState createState() => _SalesPageState();
}

class _SalesPageState extends State<SalesPage> {
  final ApiService apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> products = [];
  List<dynamic> filteredProducts = [];
  Map<int, int> selectedProducts = {}; // Product ID -> Quantity
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _searchController.addListener(_filterProducts);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterProducts() {
    final searchTerm = _searchController.text.toLowerCase();
    setState(() {
      filteredProducts = products.where((product) {
        final name = product['product_name'].toString().toLowerCase();
        return name.contains(searchTerm);
      }).toList();

      // Sort with selected items (quantity > 0) first
      filteredProducts.sort((a, b) {
        final aQty = selectedProducts[a['product_id']] ?? 0;
        final bQty = selectedProducts[b['product_id']] ?? 0;
        return bQty.compareTo(aQty); // Descending order
      });
    });
  }

  void _loadProducts() async {
    setState(() => _isLoading = true);
    try {
      var response = await apiService.getAllProducts();
      setState(() {
        products = response;
        _filterProducts(); // Initialize filtered list
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load products'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  double _calculateTotal() {
    double total = 0.0;
    selectedProducts.forEach((productId, quantity) {
      double unitPrice = double.parse(products
          .firstWhere((p) => p['product_id'] == productId)['unit_price']);
      total += unitPrice * quantity;
    });
    return total;
  }

  void _clearSale() async {
    setState(() => selectedProducts.clear());
  }

  void _processSale() async {
    if (selectedProducts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select at least one product'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      for (var entry in selectedProducts.entries) {
        int productId = entry.key;
        int quantity = entry.value;
        double unitPrice = double.parse(products
            .firstWhere((p) => p['product_id'] == productId)['unit_price']);
        double totalPrice = unitPrice * quantity;
        await apiService.addSalesTransaction(
            productId, quantity, totalPrice, 1);
      }

      _showSuccessDialog(_calculateTotal());
      setState(() => selectedProducts.clear());
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to process sale: ${e.toString()}'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSuccessDialog(double totalPrice) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Icon(
          Icons.check_circle,
          color: Colors.green,
          size: 60,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Sale Completed!',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Total: \$${totalPrice.toStringAsFixed(2)}',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Continue',
              style: GoogleFonts.poppins(
                color: Colors.deepPurple,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Make a Sale',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.deepPurple,
      ),
      body: _isLoading && products.isEmpty
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      labelText: 'Search Products',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                    ),
                  ).animate().fadeIn(delay: 100.ms),
                ),
                Expanded(
                  child: _buildProductList(),
                ),
                _buildBottomPanel(),
              ],
            ),
    );
  }

  Widget _buildProductList() {
    if (filteredProducts.isEmpty) {
      return Center(
        child: Text(
          'No products found',
          style: GoogleFonts.poppins(
            color: Colors.grey,
          ),
        ),
      );
    }

    // Separate selected and unselected products
    final selectedItems = filteredProducts
        .where((p) => (selectedProducts[p['product_id']] ?? 0) > 0)
        .toList();
    final unselectedItems = filteredProducts
        .where((p) => (selectedProducts[p['product_id']] ?? 0) == 0)
        .toList();

    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 16),
      children: [
        if (selectedItems.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
            child: Text(
              'Selected Items',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
          ),
          ...selectedItems.map((product) => _buildProductCard(product)),
          Divider(height: 32, thickness: 1),
        ],
        if (unselectedItems.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
            child: Text(
              'All Products',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
          ),
          ...unselectedItems.map((product) => _buildProductCard(product)),
        ],
      ],
    );
  }

  Widget _buildProductCard(dynamic product) {
    int productId = product['product_id'];
    int currentQty = selectedProducts[productId] ?? 0;
    double price = double.parse(product['unit_price']);

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: currentQty > 0 ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: currentQty > 0 ? Colors.deepPurple[50] : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: currentQty > 0
                    ? Colors.deepPurple[100]
                    : Colors.deepPurple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.liquor,
                color: currentQty > 0
                    ? Colors.deepPurple
                    : Colors.deepPurple.withOpacity(0.6),
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['product_name'],
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w500,
                      color: currentQty > 0
                          ? Colors.deepPurple[900]
                          : Colors.black87,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '\$${price.toStringAsFixed(2)}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: currentQty > 0
                          ? Colors.deepPurple[700]
                          : Colors.grey[600],
                    ),
                  ),
                  if (currentQty > 0) SizedBox(height: 4),
                  if (currentQty > 0)
                    Text(
                      'Qty: $currentQty • Subtotal: \$${(price * currentQty).toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
            _buildQuantityControls(productId, currentQty),
          ],
        ),
      ),
    ).animate().fadeIn();
  }

  Widget _buildQuantityControls(int productId, int currentQty) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(Icons.remove),
          onPressed: () {
            setState(() {
              if (currentQty > 1) {
                selectedProducts[productId] = currentQty - 1;
              } else {
                selectedProducts.remove(productId);
              }
              _filterProducts(); // Re-sort after change
            });
          },
          style: IconButton.styleFrom(
            backgroundColor: Colors.grey[200],
          ),
        ),
        Container(
          width: 30,
          alignment: Alignment.center,
          child: Text(
            currentQty.toString(),
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        IconButton(
          icon: Icon(Icons.add),
          onPressed: () {
            setState(() {
              selectedProducts[productId] = currentQty + 1;
              _filterProducts(); // Re-sort after change
            });
          },
          style: IconButton.styleFrom(
            backgroundColor: Colors.deepPurple[100],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomPanel() {
    final total = _calculateTotal();
    final itemCount = selectedProducts.values.fold(0, (sum, qty) => sum + qty);

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$itemCount ${itemCount == 1 ? 'item' : 'items'}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  Text(
                    'Total:',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Text(
                '\$${total.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _processSale,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 3,
              ),
              child: _isLoading
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Confirm Sale',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _clearSale,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 3,
              ),
              child: _isLoading
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Clear Items',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'api_service.dart';

// class SalesPage extends StatefulWidget {
//   @override
//   _SalesPageState createState() => _SalesPageState();
// }

// class _SalesPageState extends State<SalesPage> {
//   final ApiService apiService = ApiService();
//   final TextEditingController quantityController = TextEditingController();
//   final TextEditingController _searchController = TextEditingController();
//   int selectedProductId = -1;
//   List<dynamic> products = [];
//   List<dynamic> filteredProducts = [];
//   bool _isLoading = false;
//   double _totalPrice = 0.0;

//   @override
//   void initState() {
//     super.initState();
//     _loadProducts();
//     _searchController.addListener(_filterProducts);
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }

//   void _filterProducts() {
//     setState(() {
//       filteredProducts = products.where((product) {
//         final name = product['product_name'].toString().toLowerCase();
//         final searchTerm = _searchController.text.toLowerCase();
//         return name.contains(searchTerm);
//       }).toList();
//     });
//   }

//   void _loadProducts() async {
//     setState(() => _isLoading = true);
//     try {
//       var response = await apiService.getAllProducts();
//       setState(() {
//         products = response;
//         filteredProducts = response;
//       });
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Failed to load products'),
//           backgroundColor: Colors.redAccent,
//         ),
//       );
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   void _calculateTotal() {
//     if (selectedProductId != -1 && quantityController.text.isNotEmpty) {
//       double unitPrice = double.parse(products.firstWhere(
//           (p) => p['product_id'] == selectedProductId)['unit_price']);
//       int quantity = int.parse(quantityController.text);
//       setState(() {
//         _totalPrice = unitPrice * quantity;
//       });
//     } else {
//       setState(() => _totalPrice = 0.0);
//     }
//   }

//   void _processSale() async {
//     if (selectedProductId == -1 || quantityController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Please select a product and quantity'),
//           backgroundColor: Colors.orange,
//         ),
//       );
//       return;
//     }

//     setState(() => _isLoading = true);

//     try {
//       int quantity = int.parse(quantityController.text);
//       double unitPrice = double.parse(products.firstWhere(
//           (p) => p['product_id'] == selectedProductId)['unit_price']);
//       double totalPrice = unitPrice * quantity;

//       await apiService.addSalesTransaction(
//           selectedProductId, quantity, totalPrice, 1);

//       _showSuccessDialog(totalPrice);
//       quantityController.clear();
//       setState(() {
//         selectedProductId = -1;
//         _totalPrice = 0.0;
//       });
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Failed to process sale: ${e.toString()}'),
//           backgroundColor: Colors.redAccent,
//         ),
//       );
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   void _showSuccessDialog(double totalPrice) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(20),
//         ),
//         title: Icon(
//           Icons.check_circle,
//           color: Colors.green,
//           size: 60,
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               'Sale Completed!',
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             SizedBox(height: 10),
//             Text(
//               'Total: \$${totalPrice.toStringAsFixed(2)}',
//               style: GoogleFonts.poppins(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.deepPurple,
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text(
//               'Continue',
//               style: GoogleFonts.poppins(
//                 color: Colors.deepPurple,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Make a Sale',
//           style: GoogleFonts.poppins(
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         centerTitle: true,
//         elevation: 0,
//         backgroundColor: Colors.deepPurple,
//       ),
//       body: _isLoading && products.isEmpty
//           ? Center(child: CircularProgressIndicator())
//           : Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 children: [
//                   _buildSearchField(),
//                   SizedBox(height: 20),
//                   _buildProductDropdown(),
//                   SizedBox(height: 20),
//                   _buildQuantityField(),
//                   SizedBox(height: 20),
//                   _buildTotalPriceDisplay(),
//                   SizedBox(height: 30),
//                   _buildConfirmButton(),
//                 ],
//               ),
//             ),
//     );
//   }

//   Widget _buildSearchField() {
//     return TextField(
//       controller: _searchController,
//       decoration: InputDecoration(
//         labelText: 'Search Products',
//         labelStyle: GoogleFonts.poppins(),
//         prefixIcon: Icon(Icons.search),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//         ),
//         filled: true,
//         fillColor: Colors.grey[100],
//       ),
//     ).animate().fadeIn(delay: 100.ms);
//   }

//   Widget _buildProductDropdown() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Select Product',
//           style: GoogleFonts.poppins(
//             fontSize: 14,
//             color: Colors.grey[600],
//           ),
//         ),
//         SizedBox(height: 8),
//         Container(
//           decoration: BoxDecoration(
//             border: Border.all(color: Colors.grey[300]!),
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 12.0),
//             child: DropdownButton<int>(
//               isExpanded: true,
//               value: selectedProductId == -1 ? null : selectedProductId,
//               hint: Text(
//                 'Choose a product',
//                 style: GoogleFonts.poppins(),
//               ),
//               items: filteredProducts.map<DropdownMenuItem<int>>((product) {
//                 return DropdownMenuItem<int>(
//                   value: product['product_id'],
//                   child: Text(
//                     '${product['product_name']} ${product['product_unit']} @\$${product['unit_price']}',
//                     style: GoogleFonts.poppins(),
//                   ),
//                 );
//               }).toList(),
//               onChanged: (value) {
//                 setState(() {
//                   selectedProductId = value!;
//                   _calculateTotal();
//                 });
//               },
//               underline: SizedBox(), // Remove default underline
//             ),
//           ),
//         ),
//       ],
//     ).animate().fadeIn(delay: 200.ms);
//   }

//   Widget _buildQuantityField() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Quantity',
//           style: GoogleFonts.poppins(
//             fontSize: 14,
//             color: Colors.grey[600],
//           ),
//         ),
//         SizedBox(height: 8),
//         TextField(
//           controller: quantityController,
//           decoration: InputDecoration(
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(10),
//             ),
//             hintText: 'Enter quantity',
//             suffixIcon: IconButton(
//               icon: Icon(Icons.add),
//               onPressed: () {
//                 if (quantityController.text.isEmpty) {
//                   quantityController.text = '1';
//                 } else {
//                   quantityController.text =
//                       (int.parse(quantityController.text) + 1).toString();
//                 }
//                 _calculateTotal();
//               },
//             ),
//             prefixIcon: IconButton(
//               icon: Icon(Icons.remove),
//               onPressed: () {
//                 if (quantityController.text.isNotEmpty &&
//                     int.parse(quantityController.text) > 1) {
//                   quantityController.text =
//                       (int.parse(quantityController.text) - 1).toString();
//                   _calculateTotal();
//                 }
//               },
//             ),
//           ),
//           keyboardType: TextInputType.number,
//           onChanged: (value) => _calculateTotal(),
//         ),
//       ],
//     ).animate().fadeIn(delay: 300.ms);
//   }

//   Widget _buildTotalPriceDisplay() {
//     return Container(
//       padding: EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.deepPurple.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             'Total:',
//             style: GoogleFonts.poppins(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           Text(
//             '\$${_totalPrice.toStringAsFixed(2)}',
//             style: GoogleFonts.poppins(
//               fontSize: 24,
//               fontWeight: FontWeight.bold,
//               color: Colors.deepPurple,
//             ),
//           ),
//         ],
//       ),
//     ).animate().fadeIn(delay: 400.ms);
//   }

//   Widget _buildConfirmButton() {
//     return SizedBox(
//       width: double.infinity,
//       child: ElevatedButton(
//         onPressed: _isLoading ? null : _processSale,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: Colors.deepPurple,
//           foregroundColor: Colors.white,
//           padding: EdgeInsets.symmetric(vertical: 16),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//           elevation: 5,
//         ),
//         child: _isLoading
//             ? SizedBox(
//                 height: 20,
//                 width: 20,
//                 child: CircularProgressIndicator(
//                   strokeWidth: 2,
//                   color: Colors.white,
//                 ),
//               )
//             : Text(
//                 'Confirm Sale',
//                 style: GoogleFonts.poppins(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//       ),
//     ).animate().fadeIn(delay: 500.ms);
//   }
// }
