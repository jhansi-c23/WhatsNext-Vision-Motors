public class InventoryHandler {

    public static void validateStock(List<Vehicle_Order__c> orders) {
        Set<Id> vehicleIds = new Set<Id>();

        for (Vehicle_Order__c ord : orders) {
            if (ord.Vehicle__c != null) {
                vehicleIds.add(ord.Vehicle__c);
            }
        }

        Map<Id, Inventory__c> inventoryMap = new Map<Id, Inventory__c>();

        for (Inventory__c inv : [
            SELECT Id, Vehicle__c, Available_Quantity__c
            FROM Inventory__c
            WHERE Vehicle__c IN :vehicleIds
        ]) {
            inventoryMap.put(inv.Vehicle__c, inv);
        }

        for (Vehicle_Order__c ord : orders) {
            if (ord.Vehicle__c == null) continue;

            Inventory__c inv = inventoryMap.get(ord.Vehicle__c);

            if (inv == null || inv.Available_Quantity__c == null ||
                inv.Available_Quantity__c < ord.Quantity__c) {
                ord.addError('Insufficient vehicle stock. Order cannot be placed.');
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
}