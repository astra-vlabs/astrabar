<?php
// Database connection
require 'config.php';

// Function to fetch daily stock and sales data
function get_daily_cash_report($cashier_id) {
    global $conn;
    
    $query = "SELECT 
                c.fullname,
                p.product_id,
                p.product_name,
                p.product_unit,
                p.unit_price,
                s.opening_quantity,
                COALESCE(s.stock_received_quantity, 0) AS stock_received_quantity,
                (s.opening_quantity + COALESCE(s.stock_received_quantity, 0)) AS total_stock_quantity,
                s.closing_quantity,
                s.quantity_sold,
                s.total_sales_usd,
                s.date
              FROM stock_transactions s
              INNER JOIN products p ON s.product_id = p.product_id
              INNER JOIN cashier c ON s.cashier_id = c.cashier_id
              WHERE s.cashier_id = ? AND s.date = CURDATE()";

    $stmt = $conn->prepare($query);
    $stmt->bind_param("i", $cashier_id);
    $stmt->execute();
    $result = $stmt->get_result();
    
    $sales_data = [];
    while ($row = $result->fetch_assoc()) {
        $sales_data[] = [
            "Product Name" => $row['product_name'],
            "Product Unit" => $row['product_unit'],
            "Opening Quantity" => $row['opening_quantity'],
            "Stock Received Quantity" => $row['stock_received_quantity'],
            "Total Stock Quantity" => $row['total_stock_quantity'],
            "Closing Stock Quantity" => $row['closing_quantity'],
            "Quantity Sold" => $row['quantity_sold'],
            "Selling Price" => "$" . number_format($row['unit_price'], 2),
            "Total Sales USD" => "$" . number_format($row['total_sales_usd'], 2),
        ];
    }

    return [
        "Cashier Name" => $row['cashier_name'] ?? "Unknown",
        "Date" => date("Y-m-d"),
        "Sales Data" => $sales_data
    ];
}

// Get cashier_id from request
$cashier_id = isset($_GET['cashier_id']) ? intval($_GET['cashier_id']) : 0;

if ($cashier_id > 0) {
    $report = get_daily_cash_report($cashier_id);
    
    header('Content-Type: application/json');
    echo json_encode($report, JSON_PRETTY_PRINT);
} else {
    echo json_encode(["error" => "Missing or invalid cashier_id"]);
}
?>
