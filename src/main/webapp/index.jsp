<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Grocery Billing System</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        
        body { 
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; 
            background-color: #f4f6f5; 
            color: #1f2937; 
            padding: 30px 15px; 
        }
        
        .container { 
            max-width: 860px; 
            margin: 0 auto; 
        }
        
        /* Green Header */
        .page-header { 
            background: #166534; 
            color: white; 
            padding: 22px 25px; 
            border-radius: 8px 8px 0 0; 
        }
        .page-header h1 { 
            font-size: 22px; 
            font-weight: 600; 
        }
        
        /* Card Container */
        .card { 
            background: white; 
            border: 1px solid #e5e7eb; 
            padding: 25px; 
            margin-bottom: 25px; 
        }
        .card:first-of-type { 
            border-top: none; 
            border-radius: 0 0 8px 8px; 
        }
        .card:last-of-type { 
            border-radius: 8px; 
        }
        .card h2 { 
            font-size: 17px; 
            font-weight: 600; 
            margin-bottom: 18px; 
            color: #166534; 
            border-bottom: 2px solid #f0fdf4; 
            padding-bottom: 8px; 
        }
        
        /* Fixed & Clean Discount Banner */
        .discount-banner { 
            background: #f0fdf4; 
            border: 1px solid #bbf7d0; 
            border-radius: 6px; 
            padding: 12px 16px; 
            margin-bottom: 22px; 
            font-size: 13px; 
            color: #166534; 
        }
        .discount-banner .banner-title { 
            display: block; 
            font-weight: 700; 
            color: #14532d; 
            margin-bottom: 6px; 
        }
        .discount-rules {
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
            font-size: 13px;
        }
        .discount-rules .rule-item {
            color: #166534;
        }
        .discount-rules .rule-highlight {
            font-weight: 700;
            color: #15803d;
            background: #dcfce7;
            padding: 2px 6px;
            border-radius: 4px;
        }
        .discount-rules .pipe {
            color: #86efac;
        }

        /* Form Controls */
        .form-row { margin-bottom: 18px; }
        
        label { 
            display: block; 
            font-size: 13.5px; 
            font-weight: 600; 
            margin-bottom: 7px; 
            color: #374151; 
        }
        
        input, select {
            width: 100%; 
            padding: 10px 12px; 
            font-size: 14px; 
            font-family: inherit;
            border: 1px solid #d1d5db;
            border-radius: 6px; 
            background-color: #ffffff;
            color: #1f2937;
            transition: border-color 0.2s, box-shadow 0.2s;
        }
        input:focus, select:focus { 
            outline: none; 
            border-color: #16a34a; 
            box-shadow: 0 0 0 3px rgba(22, 163, 74, 0.15); 
        }
        input::placeholder { color: #9ca3af; }

        /* Button */
        .btn-submit {
            background: #16a34a; 
            color: white; 
            border: none; 
            padding: 12px 20px;
            font-size: 15px; 
            font-weight: 600; 
            font-family: inherit;
            border-radius: 6px; 
            cursor: pointer; 
            width: 100%;
            transition: background-color 0.2s, transform 0.1s;
        }
        .btn-submit:hover { 
            background: #15803d; 
        }
        .btn-submit:active {
            transform: scale(0.99);
        }

        /* --- Improved Recent Bills Table Styling --- */
        .table-wrap {
            width: 100%;
            overflow-x: auto;
            border: 1px solid #e5e7eb;
            border-radius: 6px;
        }
        table { 
            width: 100%; 
            border-collapse: collapse; 
            font-size: 13.5px; 
            background: #ffffff;
        }
        th { 
            background: #f8fafc; 
            color: #374151; 
            font-weight: 600; 
            text-align: left; 
            padding: 12px 14px; 
            border-bottom: 1px solid #e5e7eb; 
            font-size: 12.5px;
        }
        td { 
            padding: 12px 14px; 
            border-bottom: 1px solid #f1f5f9; 
            color: #334155;
            vertical-align: middle;
        }
        tbody tr:nth-child(even) { background-color: #fbfcfb; }
        tbody tr:hover td { background: #f0fdf4; }
        tbody tr:last-child td { border-bottom: none; }

        /* Alignments */
        .col-center { text-align: center; }
        .col-right { text-align: right; }

        /* Badges & Accents */
        .id-badge {
            background: #f1f5f9;
            color: #475569;
            font-weight: 700;
            padding: 2px 7px;
            border-radius: 4px;
            font-size: 12px;
            display: inline-block;
        }
        .qty-badge {
            background: #f3f4f6;
            color: #1f2937;
            font-weight: 600;
            padding: 2px 8px;
            border-radius: 12px;
            font-size: 12px;
        }
        .discount-badge {
            background: #fef2f2;
            color: #dc2626;
            font-weight: 600;
            padding: 2px 7px;
            border-radius: 4px;
            font-size: 12.5px;
            border: 1px solid #fecaca;
        }
        .discount-none {
            color: #9ca3af;
            font-weight: normal;
        }
        .final-price { 
            font-weight: 700; 
            color: #166534; 
        }
        .date-text {
            color: #64748b;
            font-size: 12.5px;
            white-space: nowrap;
        }
    </style>
</head>
<body>

<div class="container">

    <!-- Header -->
    <div class="page-header">
        <h1>🛒 Grocery Billing System</h1>
    </div>

    <!-- Billing Form Card -->
    <div class="card">
        <h2>Generate Customer Bill</h2>

        <!-- Clean Discount Banner -->
        <div class="discount-banner">
            <span class="banner-title">Applicable Discount Slabs:</span>
            <div class="discount-rules">
                <span class="rule-item">&bull; Total &gt; ₹5,000 : <span class="rule-highlight">10% OFF</span></span>
                <span class="pipe">|</span>
                <span class="rule-item">&bull; Total ₹2,000 to ₹5,000 : <span class="rule-highlight">5% OFF</span></span>
                <span class="pipe">|</span>
                <span class="rule-item">&bull; Below ₹2,000 : <span style="color:#6b7280; font-weight:600;">No Discount</span></span>
            </div>
        </div>

        <form action="BillingServlet" method="POST">
            <div class="form-row">
                <label for="customerName">Customer Name:</label>
                <input type="text" id="customerName" name="customerName" placeholder="Enter customer name" required autocomplete="off">
            </div>

            <div class="form-row">
                <label for="productId">Select Product:</label>
                <select id="productId" name="productId" required>
                    <option value="">-- Choose Product --</option>
                    <%
                        String dbUrl = "jdbc:mysql://localhost:3306/grocery_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
                        String dbUser = "root";
                        String dbPass = "Loki@3112"; // <-- YOUR PASSWORD

                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            Connection conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                            Statement stmt = conn.createStatement();
                            ResultSet rs = stmt.executeQuery("SELECT product_id, product_name, price FROM products");

                            while(rs.next()) {
                                int id = rs.getInt("product_id");
                                String name = rs.getString("product_name");
                                double price = rs.getDouble("price");
                    %>
                                <option value="<%= id %>"><%= name %> - ₹<%= String.format("%.2f", price) %></option>
                    <%
                            }
                            conn.close();
                        } catch(Exception e) {
                            out.println("<option disabled>Error: " + e.getMessage() + "</option>");
                        }
                    %>
                </select>
            </div>

            <div class="form-row">
                <label for="quantity">Quantity:</label>
                <input type="number" id="quantity" name="quantity" min="1" max="100" value="1" required>
            </div>

            <button type="submit" class="btn-submit">Calculate Discount &amp; Generate Bill</button>
        </form>
    </div>

    <!-- Recent Bills Table Card -->
    <div class="card">
        <h2>Recent Saved Bills (From MySQL Ledger)</h2>
        <div class="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th>Bill ID</th>
                        <th>Customer</th>
                        <th>Product</th>
                        <th class="col-center">Qty</th>
                        <th class="col-right">Subtotal</th>
                        <th class="col-center">Discount</th>
                        <th class="col-right">Final Bill</th>
                        <th>Date &amp; Time</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        try {
                            Connection conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
                            // ORDER BY b.bill_id DESC displays the latest bills first
                            String sql = "SELECT b.bill_id, b.customer_name, p.product_name, b.quantity, " +
                                         "b.total_amount, b.discount_amount, b.final_amount, b.bill_date " +
                                         "FROM bills b JOIN products p ON b.product_id = p.product_id " +
                                         "ORDER BY b.bill_id DESC";
                            Statement stmt = conn.createStatement();
                            ResultSet rs = stmt.executeQuery(sql);

                            SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM yyyy, hh:mm a");

                            boolean hasData = false;
                            while(rs.next()) {
                                hasData = true;
                                double discount = rs.getDouble("discount_amount");
                                Timestamp ts = rs.getTimestamp("bill_date");
                                String formattedDate = (ts != null) ? dateFormat.format(ts) : "-";
                    %>
                                <tr>
                                    <td><span class="id-badge">#<%= rs.getInt("bill_id") %></span></td>
                                    <td><strong><%= rs.getString("customer_name") %></strong></td>
                                    <td><%= rs.getString("product_name") %></td>
                                    <td class="col-center"><span class="qty-badge"><%= rs.getInt("quantity") %></span></td>
                                    <td class="col-right">₹<%= String.format("%.2f", rs.getDouble("total_amount")) %></td>
                                    <td class="col-center">
                                        <% if (discount > 0) { %>
                                            <span class="discount-badge">-₹<%= String.format("%.2f", discount) %></span>
                                        <% } else { %>
                                            <span class="discount-none">—</span>
                                        <% } %>
                                    </td>
                                    <td class="col-right"><span class="final-price">₹<%= String.format("%.2f", rs.getDouble("final_amount")) %></span></td>
                                    <td><span class="date-text"><%= formattedDate %></span></td>
                                </tr>
                    <%
                            }
                            if(!hasData) {
                                out.println("<tr><td colspan='8' style='text-align:center; padding:20px; color:#6b7280;'>No bills generated yet.</td></tr>");
                            }
                            conn.close();
                        } catch(Exception e) {
                            out.println("<tr><td colspan='8' style='color:red; padding:15px;'>Error: " + e.getMessage() + "</td></tr>");
                        }
                    %>
                </tbody>
            </table>
        </div>
    </div>

</div>

</body>
</html>
