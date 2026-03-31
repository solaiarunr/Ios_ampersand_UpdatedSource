//
//  TransactionHistoryModel.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 14/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import Foundation
import SwiftyJSON


class TransactionHistoryModel{

    var result : [TransactionResultModel]!
    var status : Bool!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        result = [TransactionResultModel]()
        let resultArray = json["result"].arrayValue
        for resultJson in resultArray{
            let value = TransactionResultModel(fromJson: resultJson)
            result.append(value)
        }
        status = json["status"].boolValue
    }
}

class TransactionResultModel{

    var checkIn : Int!
    var checkOut : Int!
    var currency : String!
    var currencyCode : String!
    var durationType : String!
    var grandTotal : String!
    var guestName : String!
    var guest_user_firstname : String!
    var listId : Int!
    var listName : String!
    var noOfGuests : Int!
    var noOfNights : Int!
    var orderedDate : Int!
    var orderid : Int!
    var price : Double!
    var status : String!
    var transactionId : String!
    var reference_id : String!
    var id : Int!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        checkIn = json["check_in"].intValue
        checkOut = json["check_out"].intValue
        currency = json["currency"].stringValue
        currencyCode = json["currency_code"].stringValue
        durationType = json["duration_type"].stringValue
        grandTotal = json["grand_total"].stringValue
        guestName = json["guest_name"].stringValue
        guest_user_firstname = json["guest_user_firstname"].stringValue
        listId = json["list_id"].intValue
        listName = json["list_name"].stringValue
        noOfGuests = json["no_of_guests"].intValue
        noOfNights = json["no_of_nights"].intValue
        orderedDate = json["ordered_date"].intValue
        orderid = json["orderid"].intValue
        price = json["price"].doubleValue
        status = json["status"].stringValue
        transactionId = json["transaction_id"].stringValue
        reference_id = json["reference_id"].stringValue
        id = json["id"].intValue
    }
}
