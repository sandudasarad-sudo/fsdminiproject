package com.grocery;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.text.SimpleDateFormat;
import java.util.Date;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/BillingServlet")
public class BillingServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private static final String DB_URL = "jdbc:mysql://localhost:3306/grocery_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    private static final String DB_USER = "root";
    private static final String DB_PASS = "Loki@3112"; // <-- YOUR PASSWORD

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        String customerName = request.getParameter("customerName");
        int productId = Integer.parseInt(request.getParameter("productId"));
        int quantity = Integer.parseInt(request.getParameter("quantity"));

        String productName = "";
        double price = 0.0;
        int generatedBillId = 0;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

            // 1. Retrieve Price from Database
            String selectSql = "SELECT product_name, price FROM products WHERE product_id = ?";
            PreparedStatement selectStmt = conn.prepareStatement(selectSql);
            selectStmt.setInt(1, productId);
            ResultSet rs = selectStmt.executeQuery();

            if (rs.next()) {
                productName = rs.getString("product_name");
                price = rs.getDouble("price");
            }

            // 2. Calculate Discounts
            double totalAmount = price * quantity;
            double discountRate = 0.0;

            if (totalAmount > 5000) {
                discountRate = 10.0;
            } else if (totalAmount >= 2000) {
                discountRate = 5.0;
            } else {
                discountRate = 0.0;
            }

            double discountAmount = (totalAmount * discountRate) / 100.0;
            double finalAmount = totalAmount - discountAmount;

            // 3. Insert Bill Record into MySQL
            String insertSql = "INSERT INTO bills (customer_name, product_id, quantity, total_amount, discount_amount, final_amount) VALUES (?, ?, ?, ?, ?, ?)";
            PreparedStatement insertStmt = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS);
            insertStmt.setString(1, customerName);
            insertStmt.setInt(2, productId);
            insertStmt.setInt(3, quantity);
            insertStmt.setDouble(4, totalAmount);
            insertStmt.setDouble(5, discountAmount);
            insertStmt.setDouble(6, finalAmount);
            insertStmt.executeUpdate();

            ResultSet keys = insertStmt.getGeneratedKeys();
            if (keys.next()) {
                generatedBillId = keys.getInt(1);
            }

            conn.close();

            String timeStamp = new SimpleDateFormat("dd-MM-yyyy, hh:mm a").format(new Date());

            // 4. Render Clean Bill Receipt
            out.println("<!DOCTYPE html><html><head><meta charset='UTF-8'>");
            out.println("<title>Bill Receipt #" + generatedBillId + "</title>");
            out.println("<style>");
            out.println("* { box-sizing: border-box; margin: 0; padding: 0; }");
            out.println("body { font-family: 'Segoe UI', Tahoma, Geneva, sans-serif; background: #f4f6f5; color: #1f2937; padding: 40px 15px; }");
            out.println(".receipt-box { max-width: 440px; margin: 0 auto; background: white; border: 1px solid #d1d5db; border-radius: 8px; padding: 25px; box-shadow: 0 4px 10px rgba(0,0,0,0.05); }");
            out.println(".receipt-header { text-align: center; border-bottom: 2px dashed #e5e7eb; padding-bottom: 15px; margin-bottom: 15px; }");
            out.println(".receipt-header h2 { font-size: 20px; color: #166534; }");
            out.println(".receipt-header p { font-size: 13px; color: #16a34a; font-weight: 600; margin-top: 4px; }");
            out.println(".info-row { display: flex; justify-content: space-between; font-size: 13px; margin-bottom: 8px; }");
            out.println(".table-bill { width: 100%; border-collapse: collapse; margin: 15px 0; font-size: 13.5px; }");
            out.println(".table-bill td { padding: 8px 0; border-bottom: 1px solid #f3f4f6; }");
            out.println(".total-row td { font-size: 16px; font-weight: bold; color: #166534; border-top: 2px solid #166534; padding-top: 10px; }");
            out.println(".btn-group { display: flex; gap: 10px; margin-top: 20px; }");
            out.println(".btn { flex: 1; padding: 10px; text-align: center; border-radius: 6px; text-decoration: none; font-size: 14px; font-weight: 600; cursor: pointer; border: none; }");
            out.println(".btn-back { background: #e5e7eb; color: #374151; }");
            out.println(".btn-back:hover { background: #d1d5db; }");
            out.println(".btn-print { background: #16a34a; color: white; }");
            out.println(".btn-print:hover { background: #15803d; }");
            out.println("@media print { .btn-group { display: none; } body { background: white; padding: 0; } .receipt-box { border: none; box-shadow: none; padding: 0; } }");
            out.println("</style></head><body>");

            out.println("<div class='receipt-box'>");
            out.println("  <div class='receipt-header'>");
            out.println("    <h2>🛒 GROCERY BILL RECEIPT</h2>");
            out.println("    <p>Saved to Database Successfully ✔</p>");
            out.println("  </div>");

            out.println("  <div class='info-row'><span>Bill ID:</span><strong>#" + generatedBillId + "</strong></div>");
            out.println("  <div class='info-row'><span>Date:</span><span>" + timeStamp + "</span></div>");
            out.println("  <div class='info-row'><span>Customer:</span><strong>" + customerName + "</strong></div>");

            out.println("  <table class='table-bill'>");
            out.println("    <tr><td>Product:</td><td style='text-align:right;'><strong>" + productName + "</strong></td></tr>");
            out.println("    <tr><td>Unit Price:</td><td style='text-align:right;'>₹" + String.format("%.2f", price) + "</td></tr>");
            out.println("    <tr><td>Quantity:</td><td style='text-align:right;'>" + quantity + "</td></tr>");
            out.println("    <tr><td>Subtotal:</td><td style='text-align:right;'>₹" + String.format("%.2f", totalAmount) + "</td></tr>");
            out.println("    <tr><td style='color:#dc2626;'>Discount (" + (int)discountRate + "%):</td><td style='text-align:right; color:#dc2626;'>-₹" + String.format("%.2f", discountAmount) + "</td></tr>");
            out.println("    <tr class='total-row'><td>Final Payable:</td><td style='text-align:right;'>₹" + String.format("%.2f", finalAmount) + "</td></tr>");
            out.println("  </table>");

            out.println("  <div class='btn-group'>");
            out.println("    <a href='index.jsp' class='btn btn-back'>&larr; Create Another Bill</a>");
            out.println("    <button onclick='window.print()' class='btn btn-print'>Print Receipt</button>");
            out.println("  </div>");

            out.println("</div>");
            out.println("</body></html>");

        } catch (Exception e) {
            out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
        }
    }
}
