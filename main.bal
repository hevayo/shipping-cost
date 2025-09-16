import ballerina/http;

// HTTP service for shipping cost calculation
service /shipping on new http:Listener(8080) {

    // Calculate shipping cost endpoint
    resource function post cost(PackageInfo packageInfo) returns ShippingCostResponse|ErrorResponse|error {
        
        // Validate input
        if packageInfo.weight <= 0.0d {
            return {
                message: "Weight must be greater than 0",
                code: "INVALID_WEIGHT"
            };
        }
        
        if packageInfo.length <= 0.0d || packageInfo.width <= 0.0d || packageInfo.height <= 0.0d {
            return {
                message: "Dimensions must be greater than 0",
                code: "INVALID_DIMENSIONS"
            };
        }

        // Calculate base cost based on shipping method
        decimal baseCost = getBaseCost(shippingMethod = packageInfo.shippingMethod);
        if baseCost == -1.0d {
            return {
                message: "Invalid shipping method. Use: standard, express, or overnight",
                code: "INVALID_SHIPPING_METHOD"
            };
        }

        // Calculate weight-based cost
        decimal weightCost = calculateWeightCost(weight = packageInfo.weight, shippingMethod = packageInfo.shippingMethod);

        // Calculate dimension-based cost (volumetric weight)
        decimal dimensionCost = calculateDimensionCost(length = packageInfo.length, width = packageInfo.width, height = packageInfo.height);

        // Calculate zone-based cost
        decimal zoneCost = calculateZoneCost(zone = packageInfo.destinationZone);
        if zoneCost == -1.0d {
            return {
                message: "Invalid destination zone. Use: local, domestic, or international",
                code: "INVALID_ZONE"
            };
        }

        // Calculate total cost
        decimal totalCost = baseCost + weightCost + dimensionCost + zoneCost;

        // Get estimated delivery
        string estimatedDelivery = getEstimatedDelivery(shippingMethod = packageInfo.shippingMethod, zone = packageInfo.destinationZone);

        return {
            baseCost: baseCost,
            weightCost: weightCost,
            dimensionCost: dimensionCost,
            zoneCost: zoneCost,
            totalCost: totalCost,
            shippingMethod: packageInfo.shippingMethod,
            estimatedDelivery: estimatedDelivery
        };
    }

    // Health check endpoint
    resource function get health() returns map<string> {
        return {
            "status": "UP",
            "service": "Shipping Cost Calculator"
        };
    }
}

// Calculate base cost based on shipping method
function getBaseCost(string shippingMethod) returns decimal {
    match shippingMethod {
        "standard" => {
            return 5.00d;
        }
        "express" => {
            return 12.00d;
        }
        "overnight" => {
            return 25.00d;
        }
        _ => {
            return -1.0d;
        }
    }
}

// Calculate weight-based cost
function calculateWeightCost(decimal weight, string shippingMethod) returns decimal {
    decimal ratePerKg;
    
    match shippingMethod {
        "standard" => {
            ratePerKg = 2.50d;
        }
        "express" => {
            ratePerKg = 4.00d;
        }
        "overnight" => {
            ratePerKg = 6.50d;
        }
        _ => {
            ratePerKg = 2.50d;
        }
    }
    
    return weight * ratePerKg;
}

// Calculate dimension-based cost (volumetric weight)
function calculateDimensionCost(decimal length, decimal width, decimal height) returns decimal {
    // Calculate volumetric weight (L x W x H / 5000)
    decimal volumetricWeight = (length * width * height) / 5000.0d;
    
    // Charge based on volumetric weight if significant
    if volumetricWeight > 1.0d {
        return volumetricWeight * 1.50d;
    }
    
    return 0.0d;
}

// Calculate zone-based cost
function calculateZoneCost(string zone) returns decimal {
    match zone {
        "local" => {
            return 0.00d;
        }
        "domestic" => {
            return 3.00d;
        }
        "international" => {
            return 15.00d;
        }
        _ => {
            return -1.0d;
        }
    }
}

// Get estimated delivery time
function getEstimatedDelivery(string shippingMethod, string zone) returns string {
    match shippingMethod {
        "standard" => {
            match zone {
                "local" => {
                    return "2-3 business days";
                }
                "domestic" => {
                    return "3-5 business days";
                }
                "international" => {
                    return "7-14 business days";
                }
                _ => {
                    return "3-5 business days";
                }
            }
        }
        "express" => {
            match zone {
                "local" => {
                    return "1-2 business days";
                }
                "domestic" => {
                    return "2-3 business days";
                }
                "international" => {
                    return "3-7 business days";
                }
                _ => {
                    return "2-3 business days";
                }
            }
        }
        "overnight" => {
            match zone {
                "local" => {
                    return "Next business day";
                }
                "domestic" => {
                    return "Next business day";
                }
                "international" => {
                    return "1-3 business days";
                }
                _ => {
                    return "Next business day";
                }
            }
        }
        _ => {
            return "3-5 business days";
        }
    }
}