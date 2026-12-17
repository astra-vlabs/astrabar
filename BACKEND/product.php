<?php
include('config.php');

// Add a new product
function add_product($product_name, $product_unit, $unit_price, $quantity) {
    global $conn;
    $stmt = $conn->prepare("INSERT INTO products (product_name, product_unit, unit_price, quantity) VALUES (?, ?, ?, ?)");
    $stmt->bind_param("ssdi", $product_name, $product_unit, $unit_price, $quantity);
    if ($stmt->execute()) {
        return json_encode(["status" => "success", "message" => "Product added successfully."]);
    } else {
        return json_encode(["status" => "error", "message" => "Failed to add product."]);
    }
}

// Get product by ID
function get_product_by_id($product_id) {
    global $conn;
    $stmt = $conn->prepare("SELECT * FROM products WHERE product_id = ? AND status = 'active' ");
    $stmt->bind_param("i", $product_id);
    $stmt->execute();
    $result = $stmt->get_result();
    $product = $result->fetch_assoc();
    return json_encode($product);
}

// Get product by Name
function get_product_by_name($product_name) {
    global $conn;
    $stmt = $conn->prepare("SELECT * FROM products WHERE product_name LIKE ? AND status = 'active' ");
    $searchValue = "%" . $product_name . "%"; 
    $stmt->bind_param("s", $searchValue);
    $stmt->execute();

    $result = $stmt->get_result();
    $product = $result->fetch_assoc();
    return json_encode($product);
}

// Get all products
function get_all_products() {
    global $conn;
    $stmt = $conn->prepare("SELECT * FROM products WHERE quantity > 0 AND status = 'active'");
    $stmt->execute();
    $result = $stmt->get_result();
    $products = $result->fetch_all(MYSQLI_ASSOC);
    return json_encode($products);
}
?>
