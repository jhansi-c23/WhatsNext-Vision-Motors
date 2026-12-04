global class InventoryScheduler implements Schedulable {

    global void execute(SchedulableContext sc) {
        Database.executeBatch(new InventoryBatch(), 200);
    }
}