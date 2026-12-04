trigger VehicleOrderTrigger on Vehicle_Order__c
(before insert, before update, after insert) {

    if (Trigger.isBefore) {
        InventoryHandler.validateStock(Trigger.new);
        InventoryHandler.assignNearestDealer(Trigger.new);
    }

    if (Trigger.isAfter && Trigger.isInsert) {
        InventoryHandler.reduceStock(Trigger.new);
    }
}