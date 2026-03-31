//
//  CreateListModel.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 31/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import Foundation
import SwiftyJSON

class CreateListModel {
    private static var _currentModel: CreateListModel?

//    static let shared = CreateListModel()
    static var shared: CreateListModel {
        if _currentModel == nil { _currentModel = CreateListModel() }
        return _currentModel!
    }

    static func resetCurrentUser() {
        _currentModel = nil
    }
    
    var user_id = ""
    var list_id = ""
    var category_id = ""
    var list_name = ""
    var list_des = ""
    var country = ""
    var street_address = ""
    var apt_address = ""
    var city = ""
    var state = ""
    var zipcode = ""
    var common_amenities = ""
    var additional_amenities = ""
    var special_features = ""
    var photo = ""
    var safety_checklist = ""
    var fire_extinguisher = ""
    var fire_alarm = ""
    var gas_shutoff = ""
    var emergency_exit = ""
    var emergency_medical = ""
    var emergency_fire = ""
    var emergency_police = ""
    var price = ""
    var security_deposit = ""
    var instant_book = ""
    var home_rules = ""
    var weekend_fee = ""
    var service_fee = ""
    var cleaning_fee = ""
    var available_booking = ""
    var start_date = ""
    var end_date = ""
    var minimum_stay = ""
    var maximum_stay = ""
    var accesscode = ""
    var latitude = ""
    var longitude = ""
    var currency_id = ""
    var video_url = ""
    var cancellation_policy = ""
    var timezone_id = ""
    var duration_type = ""
    var hour_price = ""
    var night_availabletime = ""
    var hours_availabletime = ""
    
    //Minimum Rental Price
    var minimum_rental = ""
    var admin_minimum_rental_price = ""
    func createList(status: String) -> Parameters {
        let param = ["user_id": UserDefaultModule().getCurrentUserID()! as String, "list_id":list_id, "category_id": category_id, "list_name": list_name, "list_des": list_des, "street_address":street_address, "apt_address":apt_address, "city":city, "state":state, "zipcode":zipcode, "common_amenities":common_amenities, "additional_amenities":additional_amenities, "special_features":special_features, "photo": photo, "safety_checklist":safety_checklist, "fire_extinguisher":fire_extinguisher, "fire_alarm":fire_alarm, "gas_shutoff":gas_shutoff, "emergency_exit":emergency_exit, "emergency_medical":emergency_medical, "emergency_fire":emergency_fire, "emergency_police":emergency_police, "price":price, "security_deposit":security_deposit, "instant_book":instant_book, "home_rules":home_rules, "weekend_fee":weekend_fee, "service_fee":service_fee, "cleaning_fee":cleaning_fee, "available_booking":available_booking, "duration_type":duration_type, "hour_price":hour_price, "night_availabletime":night_availabletime, "hours_availabletime":hours_availabletime, "start_date": start_date, "end_date":end_date, "minimum_stay":minimum_stay, maximum_stay: maximum_stay, "accesscode":accesscode, "latitude":latitude, "longitude":longitude, "currency_id":currency_id, "video_url":video_url, "cancellation_policy":cancellation_policy, "timezone_id":timezone_id, "status":status,"minimum_rental":minimum_rental,"admin_minimum_rental_price":admin_minimum_rental_price]
        return param
    }
    func initialCreateList(status: String) -> Parameters {
        let param = ["user_id": UserDefaultModule().getCurrentUserID()! as String,"category_id": category_id,"city":city,"status":status, "latitude":latitude,"state":state,"longitude": longitude]
        return param
    }
    func setListValue() {
        
    }
}
class viewListingModel {

    var result : viewResult!
    var status : Bool!
    var message : String!
    var accountStatus : String!


    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        let resultJson = json["result"]
        if !resultJson.isEmpty{
            result = viewResult(fromJson: resultJson)
        }
        status = json["status"].boolValue
        message = json["message"].stringValue
        accountStatus = json["account_status"].stringValue

    }
}
class ListcollectionModel {

    var result : [viewResult]!
    var status : Bool!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        result = [viewResult]()
        let resultArray = json["result"].arrayValue
        for resultJson in resultArray{
            let value = viewResult(fromJson: resultJson)
            result.append(value)
        }
        status = json["status"].boolValue
    }
}

class viewResult {

    var accommodates : Int!
    var additionalAmenities : [AmenitiesModel]!
    var availability : String!
    var bathrooms : Int!
    var bedrooms : Int!
    var beds : Int!
    var cancellationPolicy : String!
    var cleaningFee : String!
    var commonAmenities : [AmenitiesModel]!
    var currencyCode : String!
    var currencyId : Int!
    var currencySymbol : String!
    var descriptionField : String!
    var durationType : String!
    var instantBook : String!
    var listId : String!
    var listName : String!
    var photos : [PhotoModel]!
    var price : String!
    var propertyId : Int!
    var propertyName : String!
    var roomId : Int!
    var roomName : String!
    var safetyChecklist : [AmenitiesModel]!
    var category : [CategoryTypeModel]!
    var category_id : Int!
    var safetyFeatures : [AmenitiesModel]!
    var securityDeposit : String!
    var serviceFee : String!
    var status : String!
    var videoUrl : String!
    var weekendFee : String!
    var weekendFeeStatus : String!
    var startDate : String!
    var maximumStay : Int!
    var minimumStay : Int!
    var nightAvailabletime : String!
    var hoursAvailabletime : String!
    var endDate : String!
    var hourPrice : String!
    var homeRules : String!
    var country = CountryResultModel()
    //Minimum rental price
    var minimum_rental : String!
    var admin_minimum_rental_price : Int!
    
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        category_id = json["category_id"].intValue
        accommodates = json["accommodates"].intValue
        additionalAmenities = [AmenitiesModel]()
        let additionalAmenitiesArray = json["additional_amenities"].arrayValue
        for additionalAmenitiesJson in additionalAmenitiesArray{
            let value = AmenitiesModel(fromJson: additionalAmenitiesJson)
            additionalAmenities.append(value)
        }
        endDate = json["end_date"].stringValue
        homeRules = json["home_rules"].stringValue
        hourPrice = json["hour_price"].stringValue
        hoursAvailabletime = json["hours_availabletime"].stringValue
        startDate = json["start_date"].stringValue
        country.address = json["address"].stringValue
        country.aptAddress = json["apt_address"].stringValue
        availability = json["availability"].stringValue
        bathrooms = json["bathrooms"].intValue
        bedrooms = json["bedrooms"].intValue
        beds = json["beds"].intValue
        cancellationPolicy = json["cancellation_policy"].stringValue
        country.city = json["city"].stringValue
        cleaningFee = json["cleaning_fee"].stringValue
        commonAmenities = [AmenitiesModel]()
        let commonAmenitiesArray = json["common_amenities"].arrayValue
        for commonAmenitiesJson in commonAmenitiesArray{
            let value = AmenitiesModel(fromJson: commonAmenitiesJson)
            commonAmenities.append(value)
        }
        country.countryCode = json["country_code"].stringValue
        country.countryId = json["country_id"].intValue
        country.countryName = json["country_name"].stringValue
        currencyCode = json["currency_code"].stringValue
        currencyId = json["currency_id"].intValue
        currencySymbol = json["currency_symbol"].stringValue
        descriptionField = json["description"].stringValue
        durationType = json["duration_type"].stringValue
        instantBook = json["instant_book"].stringValue
        country.lat = json["lat"].floatValue
        listId = json["list_id"].stringValue
        listName = json["list_name"].stringValue
        country.lon = json["lon"].floatValue
        maximumStay = json["maximum_stay"].intValue
        minimumStay = json["minimum_stay"].intValue
        nightAvailabletime = json["night_availabletime"].stringValue
        photos = [PhotoModel]()
        let photosArray = json["photos"].arrayValue
        for photosJson in photosArray{
            let value = PhotoModel(fromJson: photosJson)
            photos.append(value)
        }
        price = json["price"].stringValue
        propertyId = json["property_id"].intValue
        propertyName = json["property_name"].stringValue
        roomId = json["room_id"].intValue
        roomName = json["room_name"].stringValue
        safetyChecklist = [AmenitiesModel]()
        let safetyChecklistArray = json["safety_checklist"].arrayValue
        for safetyChecklistJson in safetyChecklistArray{
            let value = AmenitiesModel(fromJson: safetyChecklistJson)
            safetyChecklist.append(value)
        }
        safetyFeatures = [AmenitiesModel]()
        let safetyFeaturesArray = json["safety_features"].arrayValue
        for safetyFeaturesJson in safetyFeaturesArray{
            let value = AmenitiesModel(fromJson: safetyFeaturesJson)
            safetyFeatures.append(value)
        }
        category = [CategoryTypeModel]()
        let safetyFeaturesArray1 = json["category"].arrayValue
        for safetyFeaturesJson1 in safetyFeaturesArray1{
            let value = CategoryTypeModel(fromJson: safetyFeaturesJson1)
            category.append(value)
        }
        securityDeposit = json["security_deposit"].stringValue
        serviceFee = json["service_fee"].stringValue
        country.state = json["state"].stringValue
        status = json["status"].stringValue
        country.streetAddress = json["street_address"].stringValue
        country.timeZone = json["time_zone"].stringValue
        country.timezoneId = json["timezone_id"].intValue
        videoUrl = json["video_url"].stringValue
        weekendFee = json["weekend_fee"].stringValue
        weekendFeeStatus = json["weekend_fee_status"].stringValue
        country.zipcode = json["zipcode"].stringValue
        
        //Minimum rental price
        minimum_rental = json["minimum_rental"].stringValue
        admin_minimum_rental_price = json["admin_minimum_rental_price"].intValue
    }
}
class PhotoModel {
    var imageOrg : String!
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        imageOrg = json["image_org"].stringValue
    }
}

class CountryResultModel {
    var countryId : Int!
    var countryCode = ""
    var streetAddress = ""
    var city = ""
    var state = ""
    var zipcode = ""
    var lat : Float!
    var lon : Float!
    var timeZone : String!
    var timezoneId : Int!
    var aptAddress : String!
    var countryName : String!
    var address: String!
    init(countryId: Int = 0, streetAddress: String = "", aptAddress: String = "", city: String = "",  state: String = "", zipcode: String = "", lat: Float = 0, lon: Float = 0, timezoneId: Int = 0, timeZone: String = "", countryName: String = "") {
        self.countryId = countryId
        self.streetAddress = streetAddress
        self.aptAddress = aptAddress
        self.city = city
        self.state = state
        self.zipcode = zipcode
        self.lat = lat
        self.lon = lon
        self.timezoneId = timezoneId
        self.countryName = countryName
    }
}

class PriceModel {
    var price: String!
    var hour_price: String!
    var security_deposit: String!
    var currency_id: String!
    var weekend_fee: String!
    var cleaning_fee: String!
    var service_fee: String!
    //Minimum rental price
    var minimum_rental: String!
    var admin_minimum_rental_price : String!
    init(price: String = "", hour_price: String = "", security_deposit: String = "", currency_id: String = "",  weekend_fee: String = "", cleaning_fee: String = "", service_fee: String = "", minimum_rental: String = "",admin_minimum_rental_price:String = "") {
        self.price = price
        self.hour_price = hour_price
        self.security_deposit = security_deposit
        self.currency_id = currency_id
        self.weekend_fee = weekend_fee
        self.cleaning_fee = cleaning_fee
        self.service_fee = service_fee
        //Minimum rental price
        self.minimum_rental = minimum_rental
        self.admin_minimum_rental_price = admin_minimum_rental_price
    }
}

class CalenderModel {
    var night_availabletime: String!
    var hours_availabletime: String!
    var start_date: String!
    var end_date: String!
    var minimum_stay: String!
    var maximum_stay: String!
    var available_booking: String!

    init(night_availabletime: String = "", hours_availabletime: String = "",  start_date: String = "", end_date: String = "", minimum_stay: String = "", maximum_stay: String = "", available_booking: String = "") {
        self.night_availabletime = night_availabletime
        self.hours_availabletime = hours_availabletime
        self.start_date = start_date
        self.end_date = end_date
        self.minimum_stay = minimum_stay
        self.maximum_stay = maximum_stay
        self.available_booking = available_booking

    }
}

