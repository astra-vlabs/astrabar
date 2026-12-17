<?php
include('config.php');

// Function to get total sales revenue
function get_total_sales($cashier_id, $time_condition) {
    global $conn;
    $query = "SELECT SUM(total_sale_price) AS total_revenue 
              FROM sales_transactions 
              WHERE cashier_id = ? AND $time_condition";

    $stmt = $conn->prepare($query);
    $stmt->bind_param("i", $cashier_id);
    $stmt->execute();
    $result = $stmt->get_result()->fetch_assoc();
    return $result['total_revenue'] ?? 0;
}

// Function to get total quantity sold
function get_total_quantity_sold($cashier_id, $time_condition) {
    global $conn;
    $query = "SELECT SUM(quantity_sold) AS total_quantity 
              FROM sales_transactions 
              WHERE cashier_id = ? AND $time_condition";

    $stmt = $conn->prepare($query);
    $stmt->bind_param("i", $cashier_id);
    $stmt->execute();
    $result = $stmt->get_result()->fetch_assoc();
    return $result['total_quantity'] ?? 0;
}

// Define time conditions
$time_conditions = [
    "today" => "DATE(sale_time) = CURDATE()",
    "yesterday" => "DATE(sale_time) = CURDATE() - INTERVAL 1 DAY",
    "this_week" => "YEARWEEK(sale_time, 1) = YEARWEEK(CURDATE(), 1)", // Week starts from Monday
    "this_month" => "YEAR(sale_time) = YEAR(CURDATE()) AND MONTH(sale_time) = MONTH(CURDATE())"
];

// API Handling
$method = $_SERVER['REQUEST_METHOD'];

if ($method == 'GET' && isset($_GET['cashier_id'])) {
    $cashier_id = intval($_GET['cashier_id']);
    $sales_data = [];

    foreach ($time_conditions as $period => $condition) {
        $total_sales = get_total_sales($cashier_id, $condition);
        $total_quantity = get_total_quantity_sold($cashier_id, $condition);

        $sales_data[$period] = [
            "total_sales_revenue" => number_format($total_sales, 2),
            "total_quantity_sold" => $total_quantity
        ];
    }

    // Return JSON response
    header("Content-Type: application/json");
    header("Access-Control-Allow-Origin: *");
    header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE");
    header("Access-Control-Allow-Headers: Content-Type");


    echo json_encode(["sales_data" => $sales_data], JSON_PRETTY_PRINT);

} else {
    echo json_encode(["error" => "Missing cashier_id"]);
}
?>
