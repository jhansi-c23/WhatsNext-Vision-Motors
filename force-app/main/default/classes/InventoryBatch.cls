global class InventoryBatch implements Database.Batchable<SObject> {

    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, Available_Quantity__c, Availability_Status__c
            FROM Inventory__c
        ]);
    }

    global void execute(Database.BatchableContext bc, List<Inventory__c> records) {
        for (Inventory__c inv : records) {
            if (inv.Available_Quantity__c == null ||
                inv.Available_Quantity__c <= 0) {
                inv.Availability_Status__c = 'Out of Stock';
            } else {
                inv.Availability_Status__c = 'In Stock';
            }
        }

        update records;
    }

    global void finish(Database.BatchableContext bc) {
        System.debug('Inventory Batch Processing Completed');
    }
}