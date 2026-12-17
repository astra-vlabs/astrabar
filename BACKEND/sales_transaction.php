<?php
include('config.php');

// Add a sales transaction
function add_sales_transaction($product_id, $quantity_sold, $total_sale_price, $cashier_id) {
    global $conn;
    $stmt = $conn->prepare("INSERT INTO sales_transactions (product_id, quantity_sold, total_sale_price, cashier_id) VALUES (?, ?, ?, ?)");
    $stmt->bind_param("iiid", $product_id, $quantity_sold, $total_sale_price, $cashier_id);
    if ($stmt->execute()) {
        return json_encode(["status" => "success", "message" => "Sales transaction added successfully."]);
    } else {
        return json_encode(["status" => "error", "message" => "Failed to add sales transaction."]);
    }
}

// Get sales transactions by cashier ID
function get_sales_transactions_by_cashier_id($cashier_id) {
    global $conn;
    $stmt = $conn->prepare("SELECT * FROM sales_transactions WHERE cashier_id = ?");
    $stmt->bind_param("i", $cashier_id);
    $stmt->execute();
    $result = $stmt->get_result();
    $sales = $result->fetch_all(MYSQLI_ASSOC);
    return json_encode($sales);
}

// Get sales transactions by product ID
function get_sales_transactions_by_product_id($product_id) {
    global $conn;
    $stmt = $conn->prepare("SELECT * FROM sales_transactions WHERE product_id = ?");
    $stmt->bind_param("i", $product_id);
    $stmt->execute();
    $result = $stmt->get_result();
    $sales = $result->fetch_all(MYSQLI_ASSOC);
    return json_encode($sales);
}

// Get all sales transactions
function get_all_sales_transactions() {
    global $conn;
    $stmt = $conn->prepare("SELECT * FROM sales_transactions");
    $stmt->execute();
    $result = $stmt->get_result();
    $sales = $result->fetch_all(MYSQLI_ASSOC);
    return json_encode($sales);
}
?>
