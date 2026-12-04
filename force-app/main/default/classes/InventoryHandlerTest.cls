@isTest
private class InventoryHandlerTest {

    @isTest
    static void testInsufficientStock() {
        Vehicle__c vehicle = new Vehicle__c(Name = 'Test Vehicle');
        insert vehicle;

        Vehicle_Order__c orderRecord = new Vehicle_Order__c(
            Vehicle__c = vehicle.Id,
            Quantity__c = 5
        );

        Test.startTest();
        Database.SaveResult result = Database.insert(orderRecord, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess(),
            'Order should fail when inventory is unavailable.');
    }

    @isTest
    static void testSufficientStock() {
        Vehicle__c vehicle = new Vehicle__c(Name = 'Stock Test Vehicle');
        insert vehicle;

        Inventory__c inventory = new Inventory__c(
            Vehicle__c = vehicle.Id,
            Available_Quantity__c = 20,
            Stock_quantity__c = 20,
            Availability_Status__c = 'In Stock'
        );
        insert inventory;

        Vehicle_Order__c orderRecord = new Vehicle_Order__c(
            Vehicle__c = vehicle.Id,
            Quantity__c = 1
        );

        Test.startTest();
        Database.SaveResult result = Database.insert(orderRecord, false);
        Test.stopTest();

        System.assertEquals(true, result.isSuccess(),
            'Order should succeed when sufficient stock is available.');

        Inventory__c updatedInventory = [
            SELECT Available_Quantity__c
            FROM Inventory__c
            WHERE Id = :inventory.Id
        ];

        System.assertEquals(
            Decimal.valueOf('19'),
            updatedInventory.Available_Quantity__c,
            'Stock should reduce from 20 to 19 after successful order.'
        );
    }
}