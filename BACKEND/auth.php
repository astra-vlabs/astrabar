<?php
include('config.php');

// Register new admin account
function create_admin_account($username, $password, $email) {
    global $conn;
    $password_hash = password_hash($password, PASSWORD_BCRYPT);
    $stmt = $conn->prepare("INSERT INTO admin (username, password, email) VALUES (?, ?, ?)");
    $stmt->bind_param("sss", $username, $password_hash, $email);
    if ($stmt->execute()) {
        return json_encode(["status" => "success", "message" => "Admin account created successfully."]);
    } else {
        return json_encode(["status" => "error", "message" => "Failed to create admin account."]);
    }
}

// Login (for admin)
function admin_login($username, $password) {
    global $conn;
    $stmt = $conn->prepare("SELECT * FROM admin WHERE username = ?");
    $stmt->bind_param("s", $username);
    $stmt->execute();
    $result = $stmt->get_result();
    $admin = $result->fetch_assoc();

    if ($admin && password_verify($password, $admin['password'])) {
        return json_encode(["status" => "success", "message" => "Login successful."]);
    } else {
        return json_encode(["status" => "error", "message" => "Invalid credentials."]);
    }
}

// Forgot password (email check and update)
function reset_password($email, $new_password) {
    global $conn;
    $password_hash = password_hash($new_password, PASSWORD_BCRYPT);
    $stmt = $conn->prepare("UPDATE admin SET password = ? WHERE email = ?");
    $stmt->bind_param("ss", $password_hash, $email);
    if ($stmt->execute()) {
        return json_encode(["status" => "success", "message" => "Password updated successfully."]);
    } else {
        return json_encode(["status" => "error", "message" => "Failed to update password."]);
    }
}

// Register new cashier account
function create_cashier_account($fullname, $username, $password, $email) {
    global $conn;
    $password_hash = password_hash($password, PASSWORD_BCRYPT);
    $stmt = $conn->prepare("INSERT INTO cashier (fullname, username, password, email) VALUES (?, ?, ?, ?)");
    $stmt->bind_param("ssss", $fullname, $username, $password_hash, $email);
    if ($stmt->execute()) {
        return json_encode(["status" => "success", "message" => "Cashier account created successfully."]);
    } else {
        return json_encode(["status" => "error", "message" => "Failed to create cashier account."]);
    }
}

// Login (for cashier)
function cashier_login($username, $password) {
    global $conn;
    $stmt = $conn->prepare("SELECT cashier_id, fullname, username, email, password FROM cashier WHERE username = ?");
    $stmt->bind_param("s", $username);
    $stmt->execute();
    $result = $stmt->get_result();
    $cashier = $result->fetch_assoc();

    if ($cashier && password_verify($password, $cashier['password'])) {
        // Return only required fields
        return json_encode([
            "status" => "success",
            "message" => "Login successful.",
            "data" => [
                "cashier_id" => $cashier['cashier_id'],
                "fullname" => $cashier['fullname'],
                "username" => $cashier['username'],
                "email" => $cashier['email']
            ]
        ]);
    } else {
        return json_encode(["status" => "error", "message" => "Invalid credentials."]);
    }
}



// Forgot password (email check and update)
function reset_cashier_password($email, $new_password) {
    global $conn;

    // Check if the email exists
    $check_stmt = $conn->prepare("SELECT COUNT(*) FROM cashier WHERE email = ?");
    $check_stmt->bind_param("s", $email);
    $check_stmt->execute();
    $check_stmt->bind_result($count);
    $check_stmt->fetch();
    $check_stmt->close();

    if ($count == 0) {
        return json_encode(["status" => "error", "message" => "Email not found."]);
    }

    // Proceed to update password
    $password_hash = password_hash($new_password, PASSWORD_BCRYPT);
    $stmt = $conn->prepare("UPDATE cashier SET password = ? WHERE email = ?");
    $stmt->bind_param("ss", $password_hash, $email);

    if ($stmt->execute()) {
        return json_encode(["status" => "success", "message" => "Password updated successfully."]);
    } else {
        return json_encode(["status" => "error", "message" => "Failed to update password."]);
    }
}

?>
