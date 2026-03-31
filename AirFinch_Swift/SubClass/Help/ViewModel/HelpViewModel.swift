//
//  HelpViewModel.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 27/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import Foundation


class HelpViewModel {
    
    var helpData: HelpModel?

    public func getHelpList(onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["": ""]
    
        ParsingFunction().postDataCall(subURl: Help_URL, params: parameter, onSuccess: { (result) in
            let rootclass = HelpModel.init(fromJson: result)
            self.helpData = rootclass
            success("Success")
            
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
    
}
