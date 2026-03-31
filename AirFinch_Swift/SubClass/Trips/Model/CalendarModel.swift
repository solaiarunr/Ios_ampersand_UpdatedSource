//
//  CalendarModel.swift
//  AirFinch_Swift
//  Created by Hitasoft on 13/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import Foundation
import SwiftyJSON

class CalendarModel{

    var currency : String!
    var currencyCode : String!
    var result : [CalendarResultModel]!
    var status : Bool!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        currency = json["currency"].stringValue
        currencyCode = json["currency_code"].stringValue
        result = [CalendarResultModel]()
        let resultArray = json["result"].arrayValue
        for resultJson in resultArray{
            let value = CalendarResultModel(fromJson: resultJson)
            result.append(value)
        }
        status = json["status"].boolValue
    }
}
class CalendarResultModel{

    var availability : String!
    var durationType : String!
    var bookedDates : [BookedDateModel]!
    var calendar : [CalendarBlockModel]!
    var listId : Int!
    var listName : String!
    var price : String!
    var weekendFee : Int!
    var availability_days: Availability_daysModel!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        availability = json["availability"].stringValue
        durationType = json["duration_type"].stringValue
        bookedDates = [BookedDateModel]()
        let bookedDatesArray = json["booked_dates"].arrayValue
        for bookedDatesJson in bookedDatesArray{
            let value = BookedDateModel(fromJson: bookedDatesJson)
            bookedDates.append(value)
        }
        calendar = [CalendarBlockModel]()
        let calendarArray = json["calendar"].arrayValue
        for calendarJson in calendarArray{
            let value = CalendarBlockModel(fromJson: calendarJson)
            calendar.append(value)
        }
        
        listId = json["list_id"].intValue
        listName = json["list_name"].stringValue
        price = json["price"].stringValue
        weekendFee = json["weekend_fee"].intValue
        
        availability_days = Availability_daysModel(fromJson: json["availability_days"])
    }
}
class CalendarBlockModel{

    var endDate : Int!
    var listStatus : String!
    var notes : String!
    var price : String!
    var startDate : Int!
    
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        endDate = json["end_date"].intValue
        listStatus = json["list_status"].stringValue
        notes = json["notes"].stringValue
        price = json["price"].stringValue
        startDate = json["start_date"].intValue
    }
    init(date: Int = 0, end: Int = 0, listStatus: String = "", price: String = "", notes: String = "") {
        self.startDate = date
        self.endDate = end
        self.listStatus = listStatus
        self.price = price
        self.notes = notes
    }
}

class BookedDateModel {
    
    var endDate : Int!
    var startDate : Int!
    var fully_booked_status:String!
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        endDate = json["end_date"].intValue
        startDate = json["start_date"].intValue
        fully_booked_status = json["fully_booked_status"].stringValue
    }
}
class ReservationModel {

    var result : [ReservationResultModel]!
    var status : Bool!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        result = [ReservationResultModel]()
        let resultArray = json["result"].arrayValue
        for resultJson in resultArray{
            let value = ReservationResultModel(fromJson: resultJson)
            result.append(value)
        }
        status = json["status"].boolValue
    }
}

class ReservationResultModel {

    var address : String!
    var block : String!
    var bookedTime : String!
    var checkIn : Int!
    var checkOut : Int!
    var durationType : String!
    var enableClaim : Bool!
    var grandTotal : String!
    var guestCount : Int!
    var guestId : Int!
    var guestImage : String!
    var guestName : String!
    var hostId : Int!
    var hostImage : String!
    var hostName : String!
    var id : Int!
    var instantBook : Bool!
    var listId : Int!
    var listImage : String!
    var listName : String!
    var nightAvailabletime : String!
    var orderId : Int!
    var price : String!
    var securityDeposit : String!
    var serviceFee : String!
    var status : String!
    var admin_claim_status : String!
    
    //Minimum Rental Price
    var minimum_rental : String!
    var total_price : Double!
    
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        address = json["address"].stringValue
        block = json["block"].stringValue
        bookedTime = json["booked_time"].stringValue
        checkIn = json["check_in"].intValue
        checkOut = json["check_out"].intValue
        durationType = json["duration_type"].stringValue
        enableClaim = json["enable_claim"].boolValue
        grandTotal = json["grand_total"].stringValue
        guestCount = json["guest_count"].intValue
        guestId = json["guest_id"].intValue
        guestImage = json["guest_image"].stringValue
        guestName = json["guest_name"].stringValue
        hostId = json["host_id"].intValue
        hostImage = json["host_image"].stringValue
        hostName = json["host_name"].stringValue
        id = json["id"].intValue
        instantBook = json["instant_book"].boolValue
        listId = json["list_id"].intValue
        listImage = json["list_image"].stringValue
        listName = json["list_name"].stringValue
        nightAvailabletime = json["night_availabletime"].stringValue
        orderId = json["order_id"].intValue
        price = json["price"].stringValue
        securityDeposit = json["security_deposit"].stringValue
        serviceFee = json["service_fee"].stringValue
        status = json["status"].stringValue
        admin_claim_status = json["admin_claim_status"].stringValue
        //Minimum Rental Price
        minimum_rental = json["minimum_rental"].stringValue
        total_price = json["total_price"].doubleValue
    }
}
struct Availability_daysModel{
    
    var start_date : Int!
    var end_date : Int!
    
    init(fromJson json: JSON!){
        if json.isEmpty{ return }
        start_date = json["start_date"].intValue
        end_date = json["end_date"].intValue
    }
}
