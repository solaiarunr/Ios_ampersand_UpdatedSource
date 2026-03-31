//
//  SettingViewModel.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 25/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import Foundation

class SettingViewModel {
    
    var settingData: SettingModel?
    var StripeupdateData: StripeupdateModel?
    var adminListData: AdminListCallModel?
    var adminData: AdminDataModel?
    var currencyData: SettingCurrencyModel?
    public func changePassword(user_id: String, old_password: String, new_password: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["user_id": user_id, "old_password":old_password,"new_password":new_password]
    
        ParsingFunction().postDataCall(subURl: changePassword_URL, params: parameter, onSuccess: { (result) in
            let rootclass = SettingModel.init(fromJson: result)
            self.settingData = rootclass
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
    public func getCurrencyList(user_id: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["user_id": user_id]
    
        ParsingFunction().postDataCall(subURl: CurrencyList_URL, params: parameter, onSuccess: { (result) in
            let rootclass = SettingCurrencyModel.init(fromJson: result)
            self.currencyData = rootclass
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
    public func changeCurrency(user_id: String,currency_id: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["user_id": user_id, "currency_id":currency_id]
    
        ParsingFunction().postDataCall(subURl: ChangeCurrency_URL, params: parameter, onSuccess: { (result) in
            let rootclass = SettingModel.init(fromJson: result)
            self.settingData = rootclass
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }

    public func adminlistingproperties(onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void) {
        
        let parameter: [String: Any] = ["":""]
    
        ParsingFunction().postDataCall(subURl: Get_admin_datas, params: parameter, onSuccess: { (result) in
            let rootclass = AdminListCallModel.init(fromJson: result)
            self.adminListData = rootclass
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
    public func getAdminData(onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void) {
        
        let parameter: [String: Any] = ["":""]
    
        ParsingFunction().postDataCall(subURl: Admin_URL, params: parameter, onSuccess: { (result) in
            let rootclass = AdminDataModel.init(fromJson: result)
            self.adminData = rootclass
           
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
    public func EmailVerification(user_id: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["user_id": user_id]
    
        ParsingFunction().postDataCall(subURl: API_EMAIL_VERIFICATION, params: parameter, onSuccess: { (result) in
            let rootclass = SettingModel.init(fromJson: result)
            self.settingData = rootclass
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
    public func addHostAccount(user_id: String, code: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["user_id": user_id, "code":code, "language":"en" ]

        ParsingFunction().postDataCall(subURl: API_CONNECT_HOST_ACCOUNT, params: parameter, onSuccess: { (result) in
            let rootclass = StripeupdateModel.init(fromJson: result)
            self.StripeupdateData = rootclass
            success("Success")
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
}
