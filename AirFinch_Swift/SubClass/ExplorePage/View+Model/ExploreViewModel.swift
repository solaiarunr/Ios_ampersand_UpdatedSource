//
//  ExploreViewModel.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 27/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import Foundation

class ExploreViewModel {
    
    var exploreData: ExploreModel?
    var listData : listModel?
    
    public func getHomeData(user_id: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        var parameter = [String: Any]()
        if user_id != "" {
            parameter = ["user_id": user_id]
        }
        ParsingFunction().postDataCall(subURl: home_Page_URL, params: parameter, onSuccess: { (result) in
            let rootclass = ExploreModel.init(fromJson: result)
            self.exploreData = rootclass
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
    
    public func getlistData(user_id: String,search_key:String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        var parameter = [String: Any]()

        if user_id != "" {
            parameter = ["user_id": user_id,"search_key": search_key]
        }else {
            parameter = ["search_key": search_key]
        }
        ParsingFunction().postDataCall(subURl: LIST_SEARCH, params: parameter, onSuccess: { (result) in
            let rootclass = listModel.init(fromJson: result)
            self.listData = rootclass
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
}

