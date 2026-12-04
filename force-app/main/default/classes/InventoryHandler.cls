public class InventoryHandler {

    public static void validateStock(List<Vehicle_Order__c> orders) {
    Set<Id> vehicleIds = new Set<Id>();

    for (Vehicle_Order__c ord : orders) {
        if (ord.Vehicle__c != null) {
            vehicleIds.add(ord.Vehicle__c);
        }
    }

    Map<Id, Decimal> stockMap = new Map<Id, Decimal>();

    for (Inventory__c inv : [
        SELECT Vehicle__c, Available_Quantity__c
        FROM Inventory__c
        WHERE Vehicle__c IN :vehicleIds
        AND Available_Quantity__c > 0
    ]) {
        Decimal qty = inv.Available_Quantity__c == null
            ? 0 : inv.Available_Quantity__c;

        Decimal currentStock = stockMap.containsKey(inv.Vehicle__c)
            ? stockMap.get(inv.Vehicle__c) : 0;

        stockMap.put(inv.Vehicle__c, currentStock + qty);
    }

    for (Vehicle_Order__c ord : orders) {
        if (ord.Vehicle__c == null) continue;

        Decimal availableStock = stockMap.containsKey(ord.Vehicle__c)
            ? stockMap.get(ord.Vehicle__c) : 0;

        if (availableStock < ord.Quantity__c) {
         ord.addError(
    'Stock Debug - Vehicle: ' + ord.Vehicle__c +
    ', Order Quantity: ' + ord.Quantity__c +
    ', Available Stock: ' + availableStock
);   
        }
    }
}
    public static void assignNearestDealer(List<Vehicle_Order__c> orders) {
    Set<Id> contactIds = new Set<Id>();

    for (Vehicle_Order__c ord : orders) {
        if (ord.Customer__c != null && ord.Dealer__c == null) {
            contactIds.add(ord.Customer__c);
        }
    }

    if (contactIds.isEmpty()) return;

    Map<Id, Contact> customerMap = new Map<Id, Contact>([
        SELECT Id, City__c, State__c
        FROM Contact
        WHERE Id IN :contactIds
    ]);

    Set<String> cities = new Set<String>();

    for (Contact c : customerMap.values()) {
        if (String.isNotBlank(c.City__c)) {
            cities.add(c.City__c);
        }
    }

    if (cities.isEmpty()) return;

    Map<String, Id> dealerMap = new Map<String, Id>();

    for (Dealer__c d : [
        SELECT Id, City__c, State__c
        FROM Dealer__c
        WHERE City__c IN :cities
    ]) {
        String key = d.City__c.trim().toLowerCase() + '|' +
            (d.State__c == null ? '' : d.State__c.trim().toLowerCase());

        if (!dealerMap.containsKey(key)) {
            dealerMap.put(key, d.Id);
        }
    }

    for (Vehicle_Order__c ord : orders) {
        if (ord.Customer__c == null || ord.Dealer__c != null) continue;

        Contact c = customerMap.get(ord.Customer__c);

        if (c != null && String.isNotBlank(c.City__c)) {
            String key = c.City__c.trim().toLowerCase() + '|' +
                (c.State__c == null ? '' : c.State__c.trim().toLowerCase());

            if (dealerMap.containsKey(key)) {
                ord.Dealer__c = dealerMap.get(key);
            }
        }
    }
}
public static void reduceStock(List<Vehicle_Order__c> orders) {
    Map<Id, Decimal> orderQtyMap = new Map<Id, Decimal>();

    for (Vehicle_Order__c ord : orders) {
        if (ord.Vehicle__c == null || ord.Quantity__c == null) continue;

        Decimal currentQty = orderQtyMap.containsKey(ord.Vehicle__c)
            ? orderQtyMap.get(ord.Vehicle__c) : 0;

        orderQtyMap.put(ord.Vehicle__c, currentQty + ord.Quantity__c);
    }

    List<Inventory__c> inventoryRecords = [
        SELECT Id, Vehicle__c, Available_Quantity__c
        FROM Inventory__c
        WHERE Vehicle__c IN :orderQtyMap.keySet()
        AND Available_Quantity__c > 0
        FOR UPDATE
    ];

    for (Id vehicleId : orderQtyMap.keySet()) {
        Decimal remainingQty = orderQtyMap.get(vehicleId);

        for (Inventory__c inv : inventoryRecords) {
            if (inv.Vehicle__c != vehicleId || remainingQty <= 0) continue;

            Decimal available = inv.Available_Quantity__c;
            Decimal deduct = Math.min(available, remainingQty);

            inv.Available_Quantity__c -= deduct;
            remainingQty -= deduct;

            if (inv.Available_Quantity__c == 0) {
                inv.Availability_Status__c = 'Out of Stock';
            } else {
                inv.Availability_Status__c = 'In Stock';
            }
        }
    }

    update inventoryRecords;
}
}