package com.grocery;

import java.util.Scanner;

public class GroceryBillingTask1 {

    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);

        System.out.println("==========================================");
        System.out.println("       GROCERY BILLING SYSTEM (TASK 1)    ");
        System.out.println("==========================================");

        // Accept inputs
        System.out.print("Enter Product Name: ");
        String productName = scanner.nextLine();

        System.out.print("Enter Product Price (₹): ");
        double price = scanner.nextDouble();

        System.out.print("Enter Quantity: ");
        int quantity = scanner.nextInt();

        // 1. Calculate base purchase amount
        double totalAmount = price * quantity;

        // 2. Determine discount percentage based on criteria
        double discountRate = 0.0;
        if (totalAmount > 5000) {
            discountRate = 10.0; // 10%
        } else if (totalAmount >= 2000) {
            discountRate = 5.0;  // 5%
        } else {
            discountRate = 0.0;  // No discount
        }

        // 3. Calculate discount amount and final bill
        double discountAmount = (totalAmount * discountRate) / 100.0;
        double finalBill = totalAmount - discountAmount;

        // 4. Display the Bill Receipt
        System.out.println("\n------------------------------------------");
        System.out.println("               FINAL BILL                 ");
        System.out.println("------------------------------------------");
        System.out.printf("Product Name     : %s\n", productName);
        System.out.printf("Unit Price       : ₹%.2f\n", price);
        System.out.printf("Quantity         : %d\n", quantity);
        System.out.println("------------------------------------------");
        System.out.printf("Total Amount     : ₹%.2f\n", totalAmount);
        System.out.printf("Discount Applied : %.0f%% (-₹%.2f)\n", discountRate, discountAmount);
        System.out.println("------------------------------------------");
        System.out.printf("Final Payable    : ₹%.2f\n", finalBill);
        System.out.println("==========================================");

        scanner.close();
    }
}
