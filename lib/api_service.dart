import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://127.0.0.1:8000/api.php";

  // ----------- CASHIER AUTHENTICATION -----------

  // Cashier Registration
  static Future<Map<String, dynamic>> registerCashier(
      String fullname, String username, String password, String email) async {
    final response = await http.post(
      Uri.parse("$baseUrl?endpoint=create-cashier"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "fullname": fullname,
        "username": username,
        "password": password,
        "email": email,
      }),
    );
    return jsonDecode(response.body);
  }

  // Cashier Login
  static Future<Map<String, dynamic>> loginCashier(
      String username, String password) async {
    final response = await http.post(
      Uri.parse("$baseUrl?endpoint=cashier-login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": username,
        "password": password,
      }),
    );
    return jsonDecode(response.body);
  }

  // Reset Password
  static Future<Map<String, dynamic>> resetPassword(
      String email, String newPassword) async {
    final response = await http.post(
      Uri.parse("$baseUrl?endpoint=reset-cashier-password"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": email,
        "new_password": newPassword,
      }),
    );
    return jsonDecode(response.body);
  }

  // ----------- PRODUCT MANAGEMENT -----------

  // Add Product
  Future<Map<String, dynamic>> addProduct(String productName,
      String productUnit, double unitPrice, int quantity) async {
    final response = await http.post(
      Uri.parse("$baseUrl?endpoint=add-product"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "product_name": productName,
        "product_unit": productUnit,
        "unit_price": unitPrice,
        "quantity": quantity,
      }),
    );
    return jsonDecode(response.body);
  }

  // Get a Product by ID
  Future<Map<String, dynamic>> getProductById(int productId) async {
    final response = await http.get(
      Uri.parse("$baseUrl?endpoint=get-product&product_id=$productId"),
    );
    return jsonDecode(response.body);
  }

  // Get a Product by ID
  Future<Map<String, dynamic>> getProductByName(String productName) async {
    final response = await http.get(
      Uri.parse("$baseUrl?endpoint=get-productname&product_name=$productName"),
    );
    return jsonDecode(response.body);
  }

  // Get All Products
  Future<List<dynamic>> getAllProducts() async {
    final response = await http.get(
      Uri.parse("$baseUrl?endpoint=get-all-products"),
    );
    return jsonDecode(response.body);
  }

  // ----------- STOCK TRANSACTIONS -----------

  // Add Stock Transaction
  Future<Map<String, dynamic>> addStockTransaction(
      int productId,
      int openingQuantity,
      int stockReceivedQuantity,
      int closingQuantity,
      int quantitySold,
      int cashierId,
      double totalSalesUsd) async {
    final response = await http.post(
      Uri.parse("$baseUrl?endpoint=add-stock-transaction"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "product_id": productId,
        "opening_quantity": openingQuantity,
        "stock_received_quantity": stockReceivedQuantity,
        "closing_quantity": closingQuantity,
        "quantity_sold": quantitySold,
        "cashier_id": cashierId,
        "total_sales_usd": totalSalesUsd,
      }),
    );
    return jsonDecode(response.body);
  }

  // Get Stock Transactions by Cashier ID
  Future<List<dynamic>> getStockTransactionsByCashier(int cashierId) async {
    final response = await http.get(
      Uri.parse(
          "$baseUrl?endpoint=get-stock-transactions-by-cashier&cashier_id=$cashierId"),
    );
    return jsonDecode(response.body);
  }

  // Get Stock Transactions by Product ID
  Future<List<dynamic>> getStockTransactionsByProduct(int productId) async {
    final response = await http.get(
      Uri.parse(
          "$baseUrl?endpoint=get-stock-transactions-by-product&product_id=$productId"),
    );
    return jsonDecode(response.body);
  }

  // Get All Stock Transactions
  Future<List<dynamic>> getAllStockTransactions() async {
    final response = await http.get(
      Uri.parse("$baseUrl?endpoint=get-all-stock-transactions"),
    );
    return jsonDecode(response.body);
  }

  // ----------- SALES TRANSACTIONS -----------

  // Add Sales Transaction
  Future<Map<String, dynamic>> addSalesTransaction(int productId,
      int quantitySold, double totalSalePrice, int cashierId) async {
    final response = await http.post(
      Uri.parse("$baseUrl?endpoint=add-sales-transaction"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "product_id": productId,
        "quantity_sold": quantitySold,
        "total_sale_price": totalSalePrice,
        "cashier_id": cashierId,
      }),
    );
    return jsonDecode(response.body);
  }

  // Get Sales Transactions by Cashier ID
  Future<List<dynamic>> getSalesTransactionsByCashier(int cashierId) async {
    final response = await http.get(
      Uri.parse(
          "$baseUrl?endpoint=get-sales-transactions-by-cashier&cashier_id=$cashierId"),
    );
    return jsonDecode(response.body);
  }

  // Get Sales Transactions by Product ID
  Future<List<dynamic>> getSalesTransactionsByProduct(int productId) async {
    final response = await http.get(
      Uri.parse(
          "$baseUrl?endpoint=get-sales-transactions-by-product&product_id=$productId"),
    );
    return jsonDecode(response.body);
  }

  // Get All Sales Transactions
  Future<List<dynamic>> getAllSalesTransactions() async {
    final response = await http.get(
      Uri.parse("$baseUrl?endpoint=get-all-sales-transactions"),
    );
    return jsonDecode(response.body);
  }
}
