//
//  ReviewAndPayViewModel.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 03/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import Foundation

class ReviewAndPayViewModel {

    var reviewModel: ReviewAndPayModel?
    var settingData: SettingModel?
    var stripeModel: StripeDataModel?
    var paymentModel: PaymentModel?
    var checkStatus: CheckStatusModel?
    
    public func GetBookingDetails(user_id: String,list_id: String, type: String, start_date: String, end_date: String, booking_timing: String, guest_count: String ,id: String, reservation_id: String="", onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["user_id":user_id, "list_id":list_id, "start_date":start_date, "end_date":end_date, "booking_timing":booking_timing, "guest_count": guest_count, "id":id, "type":type]
    
        ParsingFunction().postDataCall(subURl: ListBookingDetails, params: parameter, onSuccess: { (result) in
            let rootclass = ReviewAndPayModel.init(fromJson: result)
            self.reviewModel = rootclass
            
            print(result)
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
    public func ReserveData(user_id: String,list_id: String, type: String, start_date: String, end_date: String, booking_timing: String,id: String,paytoken: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["user_id":user_id, "list_id":list_id, "start_date":start_date, "end_date":end_date, "booking_timing":booking_timing,"id":id, "type":type, "invoice_id":paytoken]
        
        ParsingFunction().postDataCall(subURl: API_BOOK_TRIP, params: parameter, onSuccess: { (result) in
            let rootclass = SettingModel.init(fromJson: result)
            self.settingData = rootclass
            print(result)
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
    public func contactHostData(user_id: String,host_id: String, message: String, list_id: String, start_date: String, end_date: String, guest_count: String ,duration_type: String,bookingtime: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["user_id":user_id, "host_id":host_id, "message":message, "list_id":list_id, "start_date":start_date, "end_date": end_date, "guest_count":guest_count, "duration_type":duration_type, "bookingtime":bookingtime]
        
        ParsingFunction().postDataCall(subURl: API_CONTACT_HOST, params: parameter, onSuccess: { (result) in
            let rootclass = SettingModel.init(fromJson: result)
            self.settingData = rootclass
            print(result)
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
    public func Changereservestatus(user_id: String,id: String, status: String, start_date: String = "", end_date: String = "", onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void){
        
        var parameter: [String: Any] = ["user_id":user_id, "id":id, "status":status]
        if status == "accept"{
            let addedParam = ["start_date":start_date,"end_date":end_date]
            parameter.merge(addedParam){(_, new) in new}
        }
        
        ParsingFunction().postDataCall(subURl: change_Reservation_Status_URL, params: parameter, onSuccess: { (result) in
            let rootclass = SettingModel.init(fromJson: result)
            self.settingData = rootclass
            print(result)
           // success("Success")
            success(rootclass.status ?? false)
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
    
    public func getStripeDetails(amount: String,currency: String,user_id: String, onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {
        let parameter: [String: Any] = ["amount": amount, "currency":currency]
        CallParsingFunction().postDataCall(subURl: BALLENCE_SHEET_URL, params: parameter, onSuccess: { (response) in
            print(response)
            let rootClass = StripeDataModel.init(fromJson: response)
            self.stripeModel = rootClass
             success(rootClass.status ?? false)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
    public func getXenditDetails(amount: String,Email: String,user_id: String, onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void) {
        let parameter: [String: Any] = ["amount": amount, "email":Email, "user_id":user_id]
        CallParsingFunction().postDataCall(subURl: BALLENCE_SHEET_URL, params: parameter, onSuccess: { (response) in
            print(response)
            let rootClass = PaymentModel.init(fromJson: response)
            self.paymentModel = rootClass
            success(rootClass.status ?? false)
        }) { (error) in
            failure(error?.localizedDescription ?? "")
        }
    }
        
    public func checkStatus(user_id: String,list_id: String, type: String, start_date: String, end_date: String, onSuccess success: @escaping (Bool) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["user_id":user_id, "list_id":list_id, "start_date":start_date, "end_date":end_date,"type":type]
        
        ParsingFunction().postDataCall(subURl: CHECK_STATUS, params: parameter, onSuccess: { (result) in
            print("checkStatus_response:\(result)")
            let rootClass = CheckStatusModel.init(fromJson: result)
            self.checkStatus = rootClass
            success(rootClass.status ?? false)
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
}
