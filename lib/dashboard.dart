import 'package:astrabar/analytics_page.dart';
import 'package:astrabar/profile.dart';
import 'package:astrabar/stock_page.dart';
import 'package:flutter/material.dart';
import 'sales_page.dart';
import 'add_product_page.dart';
import 'view_products_page.dart';
import 'update_stock_page.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

class MyAppX extends StatelessWidget {
  final List<Map<String, dynamic>> dashboardItems = [
    {
      'title': 'Make a Sale',
      'icon': Icons.point_of_sale,
      'page': SalesPage(),
      'color': Colors.deepPurple
    },
    {
      'title': 'Add Product',
      'icon': Icons.add_circle_outline,
      'page': AddProductPage(),
      'color': Colors.teal
    },
    {
      'title': 'View Products',
      'icon': Icons.inventory_2,
      'page': ViewProductsPage(),
      'color': Colors.blue
    },
    {
      'title': 'Update Stock',
      'icon': Icons.auto_graph,
      'page': UpdateStockPage(),
      'color': Colors.orange
    },
    {
      'title': 'Analytics',
      'icon': Icons.analytics,
      'page': AnalyticsPage(cashierId: 1),
      'color': Colors.pink
    },
    {
      'title': 'Stock',
      'icon': Icons.warehouse,
      'page': StockPage(),
      'color': Colors.amber
    },
    {
      'title': 'Profile',
      'icon': Icons.person,
      'page': ProfilePage(),
      'color': Colors.amber
    },
  ];

  MyAppX({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("AstraBar Dashboard"),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple, Colors.purpleAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.deepPurple.withOpacity(0.1),
              Colors.purpleAccent.withOpacity(0.05),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 100, 16, 16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  "Welcome Back!",
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.1),
                SizedBox(height: 8),
                Text(
                  "Manage your bar efficiently",
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 24),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (dashboardItems.length <= 6) {
                      return Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        alignment: WrapAlignment.center,
                        children: dashboardItems
                            .map((item) => SizedBox(
                                  width: constraints.maxWidth / 2 - 20,
                                  child: _buildDashboardCard(context, item,
                                      dashboardItems.indexOf(item)),
                                ))
                            .toList(),
                      );
                    } else {
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: AlwaysScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.1,
                        ),
                        itemCount: dashboardItems.length,
                        itemBuilder: (context, index) {
                          return _buildDashboardCard(
                              context, dashboardItems[index], index);
                        },
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SalesPage(),
            ),
          );
        },
        backgroundColor: Colors.white,
        elevation: 4,
        child: Icon(Icons.point_of_sale),
      ),
      // ),
    );
  }

  Widget _buildDashboardCard(
      BuildContext context, Map<String, dynamic> item, int index) {
    return Animate(
      effects: [
        FadeEffect(duration: 500.ms, delay: (100 * index).ms),
        ScaleEffect(duration: 500.ms, delay: (100 * index).ms)
      ],
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        shadowColor: item['color'].withOpacity(0.3),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Navigator.push(
              context,
              PageRouteBuilder(
                transitionDuration: Duration(milliseconds: 500),
                pageBuilder: (context, animation, secondaryAnimation) =>
                    item['page'],
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                  return FadeTransition(
                    opacity: animation,
                    child: child,
                  );
                },
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  item['color'].withOpacity(0.1),
                  item['color'].withOpacity(0.05),
                ],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: item['color'].withOpacity(0.2),
                  ),
                  child: Icon(
                    item['icon'],
                    size: 30,
                    color: item['color'],
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  item['title'],
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: 8),
                Container(
                  height: 2,
                  width: 40,
                  color: item['color'],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
