<?php
include('config.php');

// Add a stock transaction
function add_stock_transaction($product_id, $opening_quantity, $stock_received_quantity, $closing_quantity, $quantity_sold, $cashier_id, $total_sales_usd) {
    global $conn;
    $stmt = $conn->prepare("INSERT INTO stock_transactions (product_id, opening_quantity, stock_received_quantity, closing_quantity, quantity_sold, cashier_id, total_sales_usd) VALUES (?, ?, ?, ?, ?, ?, ?)");
    $stmt->bind_param("iiiiids", $product_id, $opening_quantity, $stock_received_quantity, $closing_quantity, $quantity_sold, $cashier_id, $total_sales_usd);
    if ($stmt->execute()) {
        return json_encode(["status" => "success", "message" => "Stock transaction added successfully."]);
    } else {
        return json_encode(["status" => "error", "message" => "Failed to add stock transaction."]);
    }
}

// Get stock transactions by cashier ID
function get_stock_transactions_by_cashier_id($cashier_id) {
    global $conn;
    $stmt = $conn->prepare("SELECT * FROM stock_transactions WHERE cashier_id = ?");
    $stmt->bind_param("i", $cashier_id);
    $stmt->execute();
    $result = $stmt->get_result();
    $transactions = $result->fetch_all(MYSQLI_ASSOC);
    return json_encode($transactions);
}

// Get stock transactions by product ID
function get_stock_transactions_by_product_id($product_id) {
    global $conn;
    $stmt = $conn->prepare("SELECT * FROM stock_transactions WHERE product_id = ?");
    $stmt->bind_param("i", $product_id);
    $stmt->execute();
    $result = $stmt->get_result();
    $transactions = $result->fetch_all(MYSQLI_ASSOC);
    return json_encode($transactions);
}

// Get all stock transactions
function get_all_stock_transactions() {
    global $conn;
    $stmt = $conn->prepare("SELECT * FROM stock_transactions");
    $stmt->execute();
    $result = $stmt->get_result();
    $transactions = $result->fetch_all(MYSQLI_ASSOC);
    return json_encode($transactions);
}
?>
