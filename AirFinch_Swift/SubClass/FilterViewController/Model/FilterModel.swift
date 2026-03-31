//
//  FilterModel.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 12/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import Foundation
import SwiftyJSON

class FilterModel {
    var result : [ExploreListing]!
    var resultCount : Int!
    var status : Bool!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        result = [ExploreListing]()
        let resultArray = json["result"].arrayValue
        for resultJson in resultArray{
            let value = ExploreListing(fromJson: resultJson)
            result.append(value)
        }
        resultCount = json["result_count"].intValue
        status = json["status"].boolValue
    }
}

class FilterData {
    
    var user_id: String!
    var check_out: String!
    var check_in: String!
    var search_key: String!
    var lat: String!
    var lon: String!
    var accommodates: String!
    var property_type: String!
    var duration_type: String!
    var room_type: String!
    var category_type: [String]!
    var category_name: [String]!
    var bedrooms: String!
    var beds: String!
    var bathrooms: String!
    var price_range: String!
    var startandenddates: String!
    var amenities: String!
    var searchtype: String!
    var country_id: String!
    var list_name: String!
    var list_id: String!
    var location: String!
    var StartTimeAndDate: String!
    var EndTimeAndDate: String!
    var searchVal: String!
    init(user_id:String = UserDefaultModule().getCurrentUserID() as String? ?? "", check_in:String = "" , check_out:String = "", search_key:String = "search", lat:String = "", lon:String = "", accommodates:String = "", property_type:String = "", duration_type:String = "", room_type:String = "", bedrooms:String = "", beds:String = "", bathrooms: String = "", price_range: String = "", amenities:String = "", searchtype:String = "search",country_id:String = "",category_type:[String] = [],list_name:String = "",list_id:String = "",startandenddates:String = "",category_name:[String] = [],location:String = "", StartTimeAndDate:String = "", EndTimeAndDate:String = "",searchVal: String = "") {
        self.user_id = user_id
        self.check_in = check_in
        self.check_out = check_out
        self.accommodates = accommodates
        self.property_type = property_type
        self.duration_type = duration_type
        self.room_type = room_type
        self.bedrooms = bedrooms
        self.beds = beds
        self.bathrooms = bathrooms
        self.price_range = price_range
        self.amenities = amenities
        self.search_key = search_key
        self.lat = lat
        self.lon = lon
        self.searchtype = searchtype
        self.country_id = country_id
        self.category_type = category_type
        self.list_name = list_name
        self.list_id = list_id
        self.startandenddates = startandenddates
        self.category_name = category_name
        self.location = location
        self.StartTimeAndDate = StartTimeAndDate
        self.EndTimeAndDate = EndTimeAndDate
        self.searchVal = searchVal
    }
}
