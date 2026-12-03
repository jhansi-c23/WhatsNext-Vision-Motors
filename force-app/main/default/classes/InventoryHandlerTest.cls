@isTest
private class InventoryHandlerTest {

    @isTest
    static void testInsufficientStock() {

        Vehicle__c vehicle = new Vehicle__c(
            Name = 'Test Vehicle'
        );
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
}