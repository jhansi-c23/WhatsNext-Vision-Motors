trigger VehicleOrderTrigger on Vehicle_Order__c (before insert, before update) {
    InventoryHandler.assignNearestDealer(Trigger.new);
    InventoryHandler.validateStock(Trigger.new);
}