@IsTest
private class GetOrderStatusTest {
    @TestSetup
    static void setup() {
        Contact buyer = new Contact(LastName = 'Buyer', Email = 'buyer@example.com');
        Contact other = new Contact(LastName = 'Other', Email = 'other@example.com');
        insert new List<Contact>{ buyer, other };
        insert new Customer_Order__c(
            Order_Number__c = 'TEST-1001',
            Status__c = 'Shipped',
            Expected_Delivery__c = Date.today().addDays(2),
            Contact__c = buyer.Id
        );
    }

    private static GetOrderStatus.Request request(String num, String email, String id) {
        GetOrderStatus.Request r = new GetOrderStatus.Request();
        r.orderNumber = num;
        r.email = email;
        r.verifiedCustomerId = id;
        return r;
    }

    @IsTest
    static void returnsStatusOnlyToTheVerifiedOwner() {
        String buyer = [SELECT Id FROM Contact WHERE LastName = 'Buyer'].Id;
        String other = [SELECT Id FROM Contact WHERE LastName = 'Other'].Id;

        Test.startTest();
        List<GetOrderStatus.Response> res = GetOrderStatus.getStatus(
            new List<GetOrderStatus.Request>{
                request('TEST-1001', 'BUYER@example.com', buyer),
                request('TEST-1001', 'buyer@example.com', other),
                request('TEST-1001', 'other@example.com', buyer),
                request('NOPE', 'buyer@example.com', buyer),
                request('TEST-1001', 'buyer@example.com', null),
                request('', null, null)
            });
        Test.stopTest();

        Assert.areEqual(6, res.size());
        Assert.isTrue(res[0].found);
        Assert.areEqual('Shipped', res[0].status);
        for (Integer i = 1; i < 6; i++) {
            Assert.isFalse(res[i].found);
            Assert.isNull(res[i].status);
        }
    }
}