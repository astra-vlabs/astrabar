import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class AnalyticsPage extends StatefulWidget {
  final int cashierId;

  const AnalyticsPage({Key? key, required this.cashierId}) : super(key: key);

  @override
  _AnalyticsPageState createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  Map<String, dynamic>? salesData;
  bool isLoading = true;
  String errorMessage = "";
  String _timeRange = 'daily'; // 'daily', 'weekly', 'monthly'

  @override
  void initState() {
    super.initState();
    fetchAnalytics();
  }

  Future<void> fetchAnalytics() async {
    try {
      setState(() => isLoading = true);
      final response = await http.get(
        Uri.parse(
            "http://127.0.0.1/astrabar/analytics.php?cashier_id=${widget.cashierId}&time_range=$_timeRange"),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data.containsKey("sales_data")) {
          setState(() {
            salesData = data["sales_data"];
            isLoading = false;
            errorMessage = "";
          });
        } else {
          throw Exception("Invalid response format");
        }
      } else {
        throw Exception(
            "Failed to load analytics data (Status: ${response.statusCode})");
      }
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  void _changeTimeRange(String range) {
    setState(() => _timeRange = range);
    fetchAnalytics();
  }

  Widget _buildTimeRangeSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildTimeRangeButton('Overview', 'overview'),
          // _buildTimeRangeButton('Weekly', 'weekly'),
          // _buildTimeRangeButton('Monthly', 'monthly'),
        ],
      ),
    );
  }

  Widget _buildTimeRangeButton(String label, String value) {
    return ElevatedButton(
      onPressed: () => _changeTimeRange(value),
      style: ElevatedButton.styleFrom(
        backgroundColor:
            _timeRange == value ? Colors.deepPurple : Colors.grey[300],
        foregroundColor: _timeRange == value ? Colors.white : Colors.black87,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      child: Text(label),
    );
  }

  Widget _buildRevenueChart() {
    if (salesData == null || salesData!.isEmpty) return SizedBox();

    List<ChartData> chartData = salesData!.entries.map((entry) {
      return ChartData(
        entry.key,
        double.parse(entry.value['total_sales_revenue'].toString()),
      );
    }).toList();

    return Container(
      height: 250,
      padding: EdgeInsets.all(16),
      child: SfCartesianChart(
        primaryXAxis: CategoryAxis(
          labelStyle: GoogleFonts.poppins(fontSize: 12),
        ),
        primaryYAxis: NumericAxis(
          numberFormat: NumberFormat.currency(symbol: '\$', decimalDigits: 0),
          labelStyle: GoogleFonts.poppins(fontSize: 12),
        ),
        series: <CartesianSeries<ChartData, String>>[
          ColumnSeries<ChartData, String>(
            dataSource: chartData,
            xValueMapper: (ChartData data, _) => data.x,
            yValueMapper: (ChartData data, _) => data.y,
            color: Colors.deepPurple,
            borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
            dataLabelSettings: DataLabelSettings(
              isVisible: true,
              labelAlignment: ChartDataLabelAlignment.top,
              textStyle: GoogleFonts.poppins(fontSize: 10),
            ),
          ),
        ],
        tooltipBehavior: TooltipBehavior(enable: true),
      ),
    );
  }

  Widget _buildTopProducts() {
    if (salesData == null || !salesData!.containsKey('top_products')) {
      return SizedBox();
    }

    List<dynamic> topProducts = salesData!['top_products'];

    return Card(
      elevation: 3,
      margin: EdgeInsets.all(16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top Selling Products',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12),
            ...topProducts.map((product) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.deepPurple.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.liquor, color: Colors.deepPurple),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product['product_name'],
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '${product['total_quantity']} sold • \$${product['total_revenue']}',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards() {
    if (salesData == null || !salesData!.containsKey('summary')) {
      return SizedBox();
    }

    Map<String, dynamic> summary = salesData!['summary'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          Expanded(
              child: _buildSummaryCard('Total Revenue',
                  '\$${summary['total_revenue']}', Icons.attach_money)),
          SizedBox(width: 12),
          Expanded(
              child: _buildSummaryCard('Items Sold',
                  '${summary['total_quantity']}', Icons.shopping_cart)),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.deepPurple, size: 24),
            SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Sales Analytics',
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
            onPressed: fetchAnalytics,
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
                          onPressed: fetchAnalytics,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                          ),
                          child: Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : salesData == null || salesData!.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.analytics_outlined,
                              size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'No sales data available',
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
                          SizedBox(height: 16),
                          _buildTimeRangeSelector(),
                          SizedBox(height: 16),
                          _buildSummaryCards(),
                          SizedBox(height: 16),
                          _buildRevenueChart(),
                          _buildTopProducts(),
                          SizedBox(height: 20),
                        ],
                      ),
                    ),
    );
  }
}

class ChartData {
  final String x;
  final double y;

  ChartData(this.x, this.y);
}
