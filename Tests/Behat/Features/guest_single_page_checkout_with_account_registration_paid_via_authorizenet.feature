@regression
@ticket-BB-28223
@fixture-OroFlatRateShippingBundle:FlatRateIntegration.yml
@fixture-OroCheckoutBundle:Shipping.yml
@fixture-OroPaymentBundle:ProductsAndShoppingListsForPayments.yml
@behat-test-env
Feature: Guest single page checkout with account registration paid via AuthorizeNet
  In order to purchase goods and get an account in one go
  As a Guest customer
  I want to see the "Thank You" page after I register during a single page checkout that is paid via Authorize.Net

  Scenario: Feature background
    Given sessions active:
      | Admin | first_session  |
      | Guest | second_session |
    And I enable configuration options:
      | oro_shopping_list.availability_for_guests |
      | oro_checkout.guest_checkout               |

  Scenario: Create new AuthorizeNet Integration
    Given I proceed as the Admin
    And I login as administrator
    When I go to System/Integrations/Manage Integrations
    And I click "Create Integration"
    And I select "Authorize.Net" from "Type"
    And I fill "Authorize.Net Form" with:
      | Name                      | AuthorizeNet         |
      | Label                     | Authorize            |
      | Short Label               | Au                   |
      | Allowed Credit Card Types | Mastercard           |
      | API Login ID              | qwer1234             |
      | Transaction Key           | qwerty123456         |
      | Client Key                | qwer12345            |
      | Require CVV Entry         | true                 |
      | Payment Action            | Authorize and Charge |
      | Status                    | Active               |
    And I save and close form
    Then I should see "Integration saved" flash message
    And I should see AuthorizeNet in grid
    And I create payment rule with "AuthorizeNet" payment method
    And I activate "Single Page Checkout" workflow

  Scenario: Guest registers during the single page checkout paid via AuthorizeNet
    Given I proceed as the Guest
    And I am on homepage
    And type "SKU123" in "search"
    And I click "Search Button"
    And I click "product1"
    When I click "Add to Shopping List"
    Then I should see "Product has been added to" flash message and I close it
    When I open shopping list widget
    And I click "Open List"
    And I click on "Create Order"
    And I click on "Add Address Single Page Checkout Btn" with title "Add" in element "Single Page Checkout Billing Section"
    And I fill "New Address Popup Form" with:
      | First Name      | Tester1          |
      | Last Name       | Testerson1       |
      | Email           | tester1@test.com |
      | Street          | Fifth avenue     |
      | City            | Berlin           |
      | Country         | Germany          |
      | State           | Berlin           |
      | Zip/Postal Code | 10115            |
    And I click "Add Address" in modal window
    And I scroll to top
    And I click on "Add Address Single Page Checkout Btn" with title "Add" in element "Single Page Checkout Shipping Section"
    And I fill "New Address Popup Form" with:
      | First Name      | Tester1      |
      | Last Name       | Testerson1   |
      | Street          | Fifth avenue |
      | City            | Berlin       |
      | Country         | Germany      |
      | State           | Berlin       |
      | Zip/Postal Code | 10115        |
    And I click "Add Address" in modal window
    And I check "Flat Rate" on the checkout page
    And I fill "Credit Card Form" with:
      | CreditCardNumber | 5424000000000015 |
      | Month            | 11               |
      | Year             | 2027             |
      | CVV              | 123              |
    And I type "tester1@test.com" in "Email Address"
    And I type "Strong1@Pass" in "Password"
    And I type "Strong1@Pass" in "Confirm Password"
    And I wait "Submit Order" button
    When I click "Submit Order"
    Then I see the "Thank You" page with "Thank You For Your Purchase!" title
    And I should see "Please check your email to complete registration" flash message
