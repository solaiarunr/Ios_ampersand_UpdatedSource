//
//  TripsViewModel.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 13/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import Foundation

class TripsViewModel {
    
    var tripsModel: TripsModel?
    var calendarModel: CalendarModel?
    var reservationModel: ReservationModel?

    public func getTripsData(user_id: String,offset: String, limit: String, recent: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["user_id":user_id, "offset":offset, "limit":limit, "recent":recent, "time_zone": "\(Date().timeIntervalSince1970)"]
    
        ParsingFunction().postDataCall(subURl: Get_TRIPS_URL, params: parameter, onSuccess: { (result) in
            let rootclass = TripsModel.init(fromJson: result)
            self.tripsModel = rootclass
            print(result)
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
    public func getCalenderData(user_id: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["user_id":user_id]
    
        ParsingFunction().postDataCall(subURl: calendar_URL, params: parameter, onSuccess: { (result) in
            let rootclass = CalendarModel.init(fromJson: result)
            self.calendarModel = rootclass
            print(result)
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
    public func getReservationData(user_id: String,offset: String, limit: String, recent: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["user_id":user_id, "offset":offset, "limit":limit, "recent":recent, "time_zone": "\(Date().timeIntervalSince1970)"]
    
        ParsingFunction().postDataCall(subURl: reservation_URL, params: parameter, onSuccess: { (result) in
            let rootclass = ReservationModel.init(fromJson: result)
            self.reservationModel = rootclass
            print(result)
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
    
    public func chageCalenderStatus(user_id: String,list_id: String, calendar: String, status: String,price: String,notes: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["user_id":user_id, "list_id":list_id, "calendar":calendar, "status":status, "price": price, "notes": notes]
    
        ParsingFunction().postDataCall(subURl: API_CHANGE_CALENDAR_STATUS, params: parameter, onSuccess: { (result) in
            let rootclass = ReservationModel.init(fromJson: result)
            self.reservationModel = rootclass
            print(result)
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
}
