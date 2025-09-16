// Package information for shipping cost calculation
public type PackageInfo record {
    decimal weight; // Weight in kg
    decimal length; // Length in cm
    decimal width;  // Width in cm
    decimal height; // Height in cm
    string destinationZone; // Zone: local, domestic, international
    string shippingMethod; // Method: standard, express, overnight
};

// Shipping cost response
public type ShippingCostResponse record {
    decimal baseCost;
    decimal weightCost;
    decimal dimensionCost;
    decimal zoneCost;
    decimal totalCost;
    string shippingMethod;
    string estimatedDelivery;
};

// Error response for invalid requests
public type ErrorResponse record {
    string message;
    string code;
};