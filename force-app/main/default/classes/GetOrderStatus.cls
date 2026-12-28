public with sharing class GetOrderStatus {
    private static final String NOT_FOUND =
        'No order found for these details. A support agent can help you.';

    public class Request {
        @InvocableVariable(label='Order Number' required=true)
        public String orderNumber;
        @InvocableVariable(label='Customer Email' required=true)
        public String email;
        @InvocableVariable(label='Verified Customer Id' required=true
            description='Contact Id set by identity verification, never typed by the user')
        public String verifiedCustomerId;
    }

    public class Response {
        @InvocableVariable public Boolean found;
        @InvocableVariable public String status;
        @InvocableVariable public Date expectedDelivery;
        @InvocableVariable public String message;
    }

    @InvocableMethod(label='Get Order Status'
        description='Returns status only for an order owned by the verified customer')
    public static List<Response> getStatus(List<Request> requests) {
        Set<String> numbers = new Set<String>();
        for (Request req : requests) {
            if (String.isNotBlank(req.orderNumber)) {
                numbers.add(req.orderNumber.trim());
            }
        }

        Map<String, Customer_Order__c> orders = new Map<String, Customer_Order__c>();
        for (Customer_Order__c o : [
            SELECT Order_Number__c, Status__c, Expected_Delivery__c,
                   Contact__c, Contact__r.Email
            FROM Customer_Order__c
            WHERE Order_Number__c IN :numbers
            WITH USER_MODE
        ]) {
            orders.put(o.Order_Number__c.toLowerCase(), o);
        }

        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            res.found = false;
            res.message = NOT_FOUND;

            if (String.isNotBlank(req.orderNumber) && String.isNotBlank(req.email)
                    && String.isNotBlank(req.verifiedCustomerId)) {
                Customer_Order__c o = orders.get(req.orderNumber.trim().toLowerCase());
                if (o != null && o.Contact__c != null
                        && String.valueOf(o.Contact__c).equals(req.verifiedCustomerId)
                        && req.email.trim().equalsIgnoreCase(o.Contact__r.Email)) {
                    res.found = true;
                    res.status = o.Status__c;
                    res.expectedDelivery = o.Expected_Delivery__c;
                    res.message = 'Order found.';
                }
            }
            responses.add(res);
        }
        return responses;
    }
}