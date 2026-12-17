<?php
// Include necessary files
include('auth.php');
include('product.php');
include('stock_transaction.php');
include('sales_transaction.php');

// CORS headers must be sent before anything else
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

// Handle preflight OPTIONS request
if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    http_response_code(200);
    exit();
}

// Get the HTTP method (GET, POST, etc.)
$method = $_SERVER['REQUEST_METHOD'];

// Get the endpoint from the URL (for example, "create-admin" or "create-product")
$endpoint = isset($_GET['endpoint']) ? $_GET['endpoint'] : '';

// Parse the incoming data (for POST, PUT, etc.)
$data = json_decode(file_get_contents("php://input"), true);


// Route the requests based on the endpoint
switch ($endpoint) {
    // Auth routes
    case 'create-admin':
        if ($method == 'POST') {
            $username = $data['username'];
            $password = $data['password'];
            $email = $data['email'];
            echo create_admin_account($username, $password, $email);
        }
        break;

    case 'admin-login':
        if ($method == 'POST') {
            $username = $data['username'];
            $password = $data['password'];
            echo admin_login($username, $password);
        }
        break;

    case 'reset-password':
        if ($method == 'POST') {
            $email = $data['email'];
            $new_password = $data['new_password'];
            echo reset_password($email, $new_password);
        }
        break;

    case 'reset-cashier-password':
        if ($method == 'POST') {
            $email = $data['email'];
            $new_password = $data['new_password'];
            echo reset_cashier_password($email, $new_password);
        }
        break;

    case 'create-cashier':
        if ($method == 'POST') {
            $fullname = $data['fullname'];
            $username = $data['username'];
            $password = $data['password'];
            $email = $data['email'];
            echo create_cashier_account($fullname, $username, $password, $email);
        }
        break;

    case 'cashier-login':
        if ($method == 'POST') {
            $username = $data['username'];
            $password = $data['password'];
            echo cashier_login($username, $password);
        }
        break;

    // Product routes
    case 'add-product':
        if ($method == 'POST') {
            $product_name = $data['product_name'];
            $product_unit = $data['product_unit'];
            $unit_price = $data['unit_price'];
            $quantity = $data['quantity'];
            echo add_product($product_name, $product_unit, $unit_price, $quantity);
        }
        break;

    case 'get-product':
        if ($method == 'GET' && isset($_GET['product_id'])) {
            $product_id = $_GET['product_id'];
            echo get_product_by_id($product_id);
        }
        break;

    case 'get-productname':
        if ($method == 'GET' && isset($_GET['product_name'])) {
            $product_id = $_GET['product_id'];
            echo get_product_by_name($product_id);
        }
        break;

    case 'get-all-products':
        if ($method == 'GET') {
            echo get_all_products();
        }
        break;

    // Stock Transaction routes
    case 'add-stock-transaction':
        if ($method == 'POST') {
            $product_id = $data['product_id'];
            $opening_quantity = $data['opening_quantity'];
            $stock_received_quantity = $data['stock_received_quantity'];
            $closing_quantity = $data['closing_quantity'];
            $quantity_sold = $data['quantity_sold'];
            $cashier_id = $data['cashier_id'];
            $total_sales_usd = $data['total_sales_usd'];
            echo add_stock_transaction($product_id, $opening_quantity, $stock_received_quantity, $closing_quantity, $quantity_sold, $cashier_id, $total_sales_usd);
        }
        break;

    case 'get-stock-transactions-by-cashier':
        if ($method == 'GET' && isset($_GET['cashier_id'])) {
            $cashier_id = $_GET['cashier_id'];
            echo get_stock_transactions_by_cashier_id($cashier_id);
        }
        break;

    case 'get-stock-transactions-by-product':
        if ($method == 'GET' && isset($_GET['product_id'])) {
            $product_id = $_GET['product_id'];
            echo get_stock_transactions_by_product_id($product_id);
        }
        break;

    case 'get-all-stock-transactions':
        if ($method == 'GET') {
            echo get_all_stock_transactions();
        }
        break;

    // Sales Transaction routes
    case 'add-sales-transaction':
        if ($method == 'POST') {
            $product_id = $data['product_id'];
            $quantity_sold = $data['quantity_sold'];
            $total_sale_price = $data['total_sale_price'];
            $cashier_id = $data['cashier_id'];
            echo add_sales_transaction($product_id, $quantity_sold, $total_sale_price, $cashier_id);
        }
        break;

    case 'get-sales-transactions-by-cashier':
        if ($method == 'GET' && isset($_GET['cashier_id'])) {
            $cashier_id = $_GET['cashier_id'];
            echo get_sales_transactions_by_cashier_id($cashier_id);
        }
        break;

    case 'get-sales-transactions-by-product':
        if ($method == 'GET' && isset($_GET['product_id'])) {
            $product_id = $_GET['product_id'];
            echo get_sales_transactions_by_product_id($product_id);
        }
        break;

    case 'get-all-sales-transactions':
        if ($method == 'GET') {
            echo get_all_sales_transactions();
        }
        break;

    // Default route for unrecognized endpoint
    default:
        echo json_encode(["status" => "error", "message" => "Invalid endpoint."]);
        break;
}

?>
