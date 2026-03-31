//
//  TripsModel.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 13/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import Foundation
import SwiftyJSON

class TripsModel{

    var result : [TripsResultModel]!
    var status : Bool!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        result = [TripsResultModel]()
        let resultArray = json["result"].arrayValue
        for resultJson in resultArray{
            let value = TripsResultModel(fromJson: resultJson)
            result.append(value)
        }
        status = json["status"].boolValue
    }
}
class TripsResultModel{

    var address : String!
    var block : String!
    var cancelStatus : Bool!
    var checkIn : Int!
    var checkOut : Int!
    var currency : String!
    var currencycode : String!
    var durationType : String!
    var grandTotal : String!
    var hostId : Int!
    var hostImage : String!
    var hostName : String!
    var id : Int!
    var listId : Int!
    var listImage : String!
    var listName : String!
    var orderId : Int!
    var price : String!
    var rating : String!
    var review : String!
    var reviewStatus : Bool!
    var securityDeposit : String!
    var serviceFee : String!
    var status : String!
    var enableClaim : Bool!
    var instantBook : Bool!
    var guestCount : Int!
    var guestId : Int!
    var guestImage : String!
    var guestName : String!
    var nightAvailabletime : String!
    var admin_claim_status : String!
    var commission_fee : Double!
    
    
    //Minimum Rental Price
    var minimum_rental : String!


    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        address = json["address"].stringValue
        commission_fee = json["commission_fee"].doubleValue
        block = json["block"].stringValue
        cancelStatus = json["cancel_status"].boolValue
        checkIn = json["check_in"].intValue
        checkOut = json["check_out"].intValue
        currency = json["currency"].stringValue
        currencycode = json["currencycode"].stringValue
        durationType = json["duration_type"].stringValue
        grandTotal = json["grand_total"].stringValue
        hostId = json["host_id"].intValue
        hostImage = json["host_image"].stringValue
        hostName = json["host_name"].stringValue
        id = json["id"].intValue
        listId = json["list_id"].intValue
        listImage = json["list_image"].stringValue
        listName = json["list_name"].stringValue
        orderId = json["order_id"].intValue
        price = json["price"].stringValue
        rating = json["rating"].stringValue
        review = json["review"].stringValue
        reviewStatus = json["review_status"].boolValue
        securityDeposit = json["security_deposit"].stringValue
        serviceFee = json["service_fee"].stringValue
        status = json["status"].stringValue
        enableClaim = json["enable_claim"].boolValue
        guestCount = json["guest_count"].intValue
        guestId = json["guest_id"].intValue
        guestImage = json["guest_image"].stringValue
        guestName = json["guest_name"].stringValue
        instantBook = json["instant_book"].boolValue
        nightAvailabletime = json["night_availabletime"].stringValue
        admin_claim_status = json["admin_claim_status"].stringValue
        
        //Minimum Rental Price
        minimum_rental = json["minimum_rental"].stringValue

    }
}

