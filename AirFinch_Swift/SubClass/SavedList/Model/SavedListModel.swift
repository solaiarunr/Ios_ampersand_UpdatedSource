//
//  SavedListModel.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 18/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import Foundation
import SwiftyJSON

class SavedListModel {

    var result : [WhishedList]!
    var status : Bool!
    
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        result = [WhishedList]()
        
        if let resultArray = json["result"].array {
            for resultJson in resultArray{
                let value = WhishedList(fromJson: resultJson)
                result.append(value)
            }
        }
        else {
            if let resultArray = json["result"].dictionary {
                let value = WhishedList(fromJson: json["result"])
                result.append(value)

            }
        }
        status = json["status"].boolValue
    }

}

class WhishedList {

    var alreadyAdded : Bool!
    var defaultField : String!
    var image : String!
    var listingCount : Int!
    var wishId : Int!
    var wishName : String!
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        alreadyAdded = json["already_added"].boolValue
        defaultField = json["default"].stringValue
        image = json["image"].stringValue
        listingCount = json["listing_count"].intValue
        wishId = json["wish_id"].intValue
        wishName = json["wish_name"].stringValue
    }
} 
