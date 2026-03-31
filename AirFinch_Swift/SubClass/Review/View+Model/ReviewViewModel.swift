//
//  ReviewViewModel.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 17/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import Foundation

class ReviewViewModel {
    
    var resultModel: SettingModel?

    public func writeReview(user_id: String,list_id: String, reservation_id: String,rating: String,review: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["user_id":user_id, "list_id":list_id, "reservation_id": reservation_id, "rating": rating, "review": review]
    
        ParsingFunction().postDataCall(subURl: API_WRITE_REVIEW, params: parameter, onSuccess: { (result) in
            let rootclass = SettingModel.init(fromJson: result)
            self.resultModel = rootclass
            print(result)
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
}
