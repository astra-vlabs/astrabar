import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class StockPage extends StatefulWidget {
  const StockPage({Key? key}) : super(key: key);

  @override
  _StockPageState createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  Map<String, dynamic>? stockData;
  bool isLoading = true;
  String errorMessage = "";
  String _filter = 'all'; // 'all', 'depleting', 'depleted'

  @override
  void initState() {
    super.initState();
    fetchStockData();
  }

  Future<void> fetchStockData() async {
    try {
      setState(() => isLoading = true);
      final response =
          await http.get(Uri.parse("http://127.0.0.1/astrabar/stock.php"));

      if (response.statusCode == 200) {
        setState(() {
          stockData = json.decode(response.body);
          isLoading = false;
          errorMessage = "";
        });
      } else {
        throw Exception(
            "Failed to load stock data (Status: ${response.statusCode})");
      }
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  void _changeFilter(String filter) {
    setState(() => _filter = filter);
  }

  Widget _buildFilterChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Wrap(
        spacing: 8,
        children: [
          _buildFilterChip('All', 'all'),
          _buildFilterChip('Low Stock', 'depleting'),
          _buildFilterChip('Out of Stock', 'depleted'),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter == value,
      onSelected: (selected) => _changeFilter(selected ? value : 'all'),
      selectedColor: Colors.deepPurple,
      labelStyle: GoogleFonts.poppins(
        color: _filter == value ? Colors.white : Colors.black87,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }

  Widget _buildStockSummary() {
    if (stockData == null) return SizedBox();

    int totalProducts = (stockData?['available_products']?.length ?? 0);
    int depletingCount = (stockData?['depleting_products']?.length ?? 0);
    int depletedCount = (stockData?['depleted_products']?.length ?? 0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          _buildSummaryItem('Total', '$totalProducts', Colors.blue),
          _buildSummaryItem('Low', '$depletingCount', Colors.orange),
          _buildSummaryItem('Out', '$depletedCount', Colors.red),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.grey[700],
              ),
            ),
            SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStockIndicator(int quantity, int threshold) {
    double percentage = quantity / threshold;
    Color indicatorColor = percentage > 0.3
        ? Colors.green
        : percentage > 0.1
            ? Colors.orange
            : Colors.red;

    return Container(
      width: 8,
      height: 40,
      decoration: BoxDecoration(
        color: indicatorColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            height: percentage.clamp(0.0, 1.0) * 40,
            decoration: BoxDecoration(
              color: indicatorColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductList(
      String title, List<dynamic> products, Color statusColor) {
    if (products.isEmpty) return SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 16, 8),
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
        ),
        ...products.map((product) {
          int quantity = int.parse(product["quantity"]);
          int threshold = 5;

          return Card(
            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child:
                        Icon(Icons.liquor, color: Colors.deepPurple, size: 20),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product["product_name"],
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '$quantity in stock • Threshold: $threshold',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8),
                  _buildStockIndicator(quantity, threshold),
                ],
              ),
            ),
          ).animate().fadeIn();
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Stock Management',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: fetchStockData,
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, color: Colors.red, size: 48),
                        SizedBox(height: 16),
                        Text(
                          errorMessage,
                          style: GoogleFonts.poppins(
                            color: Colors.red,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: fetchStockData,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                          ),
                          child: Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : stockData == null || stockData!.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inventory_2_outlined,
                              size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'No stock data available',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildFilterChips(),
                          _buildStockSummary(),
                          if (_filter == 'all' || _filter == 'depleted')
                            _buildProductList(
                              'Out of Stock',
                              stockData!['depleted_products'] ?? [],
                              Colors.red,
                            ),
                          if (_filter == 'all' || _filter == 'depleting')
                            _buildProductList(
                              'Low Stock',
                              stockData!['depleting_products'] ?? [],
                              Colors.orange,
                            ),
                          if (_filter == 'all')
                            _buildProductList(
                              'In Stock',
                              stockData!['in_stock_products'] ?? [],
                              Colors.green,
                            ),
                          SizedBox(height: 20),
                        ],
                      ),
                    ),
    );
  }
}
