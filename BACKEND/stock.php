<?php
include('config.php');

// Function to get products with stock > 1
function get_depleted_products() {
    global $conn;
    $query = "SELECT product_id, product_name, product_unit, unit_price, quantity, created_at 
              FROM products 
              WHERE quantity < 1";

    $result = $conn->query($query);
    return $result->fetch_all(MYSQLI_ASSOC);
}

// Function to get products with stock > 1
function get_all_products() {
    global $conn;
    $query = "SELECT *
              FROM products 
              WHERE quantity > 0";

    $result = $conn->query($query);
    return $result->fetch_all(MYSQLI_ASSOC);
}


function get_depleting_products() {
    global $conn;
    $query = "SELECT product_id, product_name, product_unit, unit_price, quantity, created_at 
              FROM products 
              WHERE quantity > 0 AND quantity < 7";

    $result = $conn->query($query);
    return $result->fetch_all(MYSQLI_ASSOC);
}

// API Handling
$method = $_SERVER['REQUEST_METHOD'];

if ($method == 'GET') {
    $depleted_products = get_depleted_products();
    $depleting_products = get_depleting_products();
    $available_products = get_all_products();

    $response = [
        "available_products" => $available_products,
        "depleted_products" => $depleted_products,
        "depleting_products" => $depleting_products
    ];

    header('Content-Type: application/json');
    header("Access-Control-Allow-Origin: *");
    header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE");
    header("Access-Control-Allow-Headers: Content-Type");


    echo json_encode($response, JSON_PRETTY_PRINT);
} else {
    echo json_encode(["error" => "Invalid request method"]);
}
?>
