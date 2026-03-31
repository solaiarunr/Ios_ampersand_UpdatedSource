//
//  ReviewAndPayModel.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 03/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import Foundation
import SwiftyJSON

class ReviewAndPayModel {
    var result : PayResult!
    var status : Bool!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        let resultJson = json["result"]
        if !resultJson.isEmpty{
            result = PayResult(fromJson: resultJson)
        }
        status = json["status"].boolValue
    }
}

class PaymentModel {
    var status : Bool!
    var invoiceDetails : invoiceDetailsModel!
    
    init(fromJson json: JSON){
        if json.isEmpty {
            return
        }
        status = json["status"].boolValue
        let resultJson = json["invoiceDetails"]
        if !resultJson.isEmpty{
            invoiceDetails = invoiceDetailsModel(fromJson: resultJson)
        }
    }
}

class invoiceDetailsModel {
    var status: String!
    var invoice_url: String!
    var user_id: String!
    var external_id: String!
    var created: String!
    var failure_redirect_url: String!
    var payer_email: String!
    var invoice_id: String!
    var currency: String!
    var success_redirect_url: String!
    var amount: String!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        status = json["status"].stringValue
        invoice_url = json["invoice_url"].stringValue
        user_id = json["user_id"].stringValue
        external_id = json["external_id"].stringValue
        created = json["created"].stringValue
        failure_redirect_url = json["failure_redirect_url"].stringValue
        payer_email = json["payer_email"].stringValue
        invoice_id = json["invoice_id"].stringValue
        currency = json["currency"].stringValue
        success_redirect_url = json["success_redirect_url"].stringValue
        amount = json["amount"].stringValue
    }
}

class PayResult {

    var averagePrice : Float!
    var block : String!
    var bookingTime : String!
    var cancelStatus : Bool!
    var status : String!
    var claimStatus: Bool!
    var acceptStatus: Bool!
    var cancellationPolicy : String!
    var cancellationType : String!
    var cleaningFee : Float!
    var commissionFee : Float!
    var currency : String!
    var currencyCode : String!
    var date : String!
    var durationType : String!
    var endDate : Int!
    var grandTotal : String!
    var guestCount : String!
    var guestId : String!
    var guestImage : String!
    var guestName : String!
    var hostId : String!
    var hostImage : String!
    var hostName : String!
    var listCurrency : String!
    var listId : String!
    var listName : String!
    var occupancyTax : String!
    var orderId : Int!
    var returnAmount : Double!
    var securityDeposit : Float!
    var serviceFee : Float!
    var siteFee : Float!
    var startDate : Int!
    var stayFee : Float!
    var stripePublishkey : String!
    var totalDays : Double!
    var category_name : String!
    var category_image : String!
    var admin_claim_status : String!
    var decline_status : Bool!
    var claim_fee  : Double!
    //Minimum Rental Price
    var minimum_rental : String!
    var minimum_rental_price_applied : String!
    var reference_id : String!
    
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        averagePrice = json["average_price"].floatValue
        block = json["block"].stringValue
        bookingTime = json["booking_time"].stringValue
        category_name = json["category_name"].stringValue
        category_image = json["category_image"].stringValue
        status = json["status"].stringValue
        claimStatus = json["claim_status"].boolValue
        if json["accept_status"].string != nil {
            acceptStatus = json["accept_status"].boolValue
        }else {
            acceptStatus = true
        }
        claim_fee = json["claim_fee"].doubleValue
        
        decline_status = json["decline_status"].boolValue
        cancelStatus = json["cancel_status"].boolValue
        cancellationPolicy = json["cancellation_policy"].stringValue
        cancellationType = json["cancellation_type"].stringValue
        cleaningFee = json["cleaning_fee"].floatValue
        commissionFee = json["commission_fee"].floatValue
        currency = json["currency"].stringValue
        currencyCode = json["currency_code"].stringValue
        date = json["date"].stringValue
        durationType = json["duration_type"].stringValue
        endDate = json["end_date"].intValue
        grandTotal = json["grand_total"].stringValue
        guestCount = json["guest_count"].stringValue
        guestId = json["guest_id"].stringValue
        guestImage = json["guest_image"].stringValue
        guestName = json["guest_name"].stringValue
        hostId = json["host_id"].stringValue
        hostImage = json["host_image"].stringValue
        hostName = json["host_name"].stringValue
        listCurrency = json["list_currency"].stringValue
        listId = json["list_id"].stringValue
        listName = json["list_name"].stringValue
        occupancyTax = json["occupancy_tax"].stringValue
        orderId = json["order_id"].intValue
        returnAmount = json["return_amount"].doubleValue
        securityDeposit = json["security_deposit"].floatValue
        serviceFee = json["service_fee"].floatValue
        siteFee = json["site_fee"].floatValue
        startDate = json["start_date"].intValue
        stayFee = json["stay_fee"].floatValue
        stripePublishkey = json["stripe_publishkey"].stringValue
        admin_claim_status = json["admin_claim_status"].stringValue
        totalDays = json["total_days"].doubleValue
        
        //Minimum Rental Price
        minimum_rental = json["minimum_rental"].stringValue
        minimum_rental_price_applied = json["minimum_rental_price_applied"].stringValue
        reference_id = json["reference_id"].stringValue
    }
}

class StripeDataModel{
    var status: Bool!
    var customer: String!
    var ephemeralKey: String!
    var paymentIntent: String!
    
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        status = json["status"].boolValue
        customer = json["customer"].stringValue
        ephemeralKey = json["ephemeralKey"].stringValue
        paymentIntent = json["paymentIntent"].stringValue
    }
    init(status: Bool = false,customer: String = "", ephemeralKey: String = "", paymentIntent: String = "") {
        self.status = status
        self.customer = customer
        self.ephemeralKey = ephemeralKey
        self.paymentIntent = paymentIntent
    }
}
