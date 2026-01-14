public with sharing class CTLocationTracingController {
    private static final String GREEN = 'Green';

    public static List<Location_Tracing__c> getVisitors(String locationId) {
        return [
            SELECT
                Id,
                Person__c,
                Location__c,
                Visit_Date__c,
                Person__r.Token__c,
                Person__r.Health_Status__c
            FROM Location_Tracing__c
            WHERE Location__c = :locationId
            ORDER BY Visit_Date__c DESC NULLS LAST
        ];
    }

    public static List<Location_Tracing__c> getLocationsByPersonIds(
        Set<Id> personIds
    ) {
        return [
            SELECT Id, Person__c, Location__c
            FROM Location_Tracing__c
            WHERE Person__c IN :personIds AND Visit_Date__c = LAST_N_DAYS:10
            ORDER BY Visit_Date__c DESC NULLS LAST
        ];
    }

    public static List<Location_Tracing__c> getLocationsByLocationIds(
        Set<Id> locationIds
    ) {
        return [
            SELECT Id, Person__c, Location__c
            FROM Location_Tracing__c
            WHERE
                Location__c IN :locationIds
                AND Person__r.Health_Status__c = :GREEN
                AND Visit_Date__c = LAST_N_DAYS:10
            ORDER BY Visit_Date__c DESC NULLS LAST
        ];
    }

    public static List<Location_Tracing__c> checkDuplicates(
        List<Location_Tracing__c> locationTraces
    ) {
        List<Location_Tracing__c> duplicates = new List<Location_Tracing__c>();
        Set<Id> personIds = new Set<Id>();
        Set<Id> locationIds = new Set<Id>();
        for (Location_Tracing__c trace : locationTraces) {
            personIds.add(trace.Person__c);
            locationIds.add(trace.Location__c);
        }
        List<Location_Tracing__c> currentLocationTraces = [
            SELECT Id, Person__c, Location__c
            FROM Location_Tracing__c
            WHERE Person__c IN :personIds AND Location__c IN :locationIds
        ];
        Map<Id, Set<Id>> personIdsByLocationId = new Map<Id, Set<Id>>();
        for (Location_Tracing__c currentTrace : currentLocationTraces) {
            if (!personIdsByLocationId.containsKey(currentTrace.Location__c)) {
                personIdsByLocationId.put(
                    currentTrace.Location__c,
                    new Set<Id>()
                );
            }
            personIdsByLocationId.get(currentTrace.Location__c)
                .add(currentTrace.Person__c);
        }
        for (Location_Tracing__c locationTrace : locationTraces) {
            if (
                personIdsByLocationId.containsKey(locationTrace.Location__c) &&
                personIdsByLocationId.get(locationTrace.Location__c)
                    .contains(locationTrace.Person__c)
            ) {
                duplicates.add(locationTrace);
            }
        }
        return duplicates;
    }
}
