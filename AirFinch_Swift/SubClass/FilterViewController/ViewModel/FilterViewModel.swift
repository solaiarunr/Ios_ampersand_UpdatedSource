//
//  FilterViewModel.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 12/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import Foundation

class FilterViewModel {
    
    var filterData: FilterModel?
    
    func getTimeInterValInDate(_ dateString: String)->Double{
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "E, dd, MMM yyyy hh:mm a"
        if let date = dateFormatter.date(from: dateString) {
            let timeInterval = date.timeIntervalSince1970
            let timeInter = Double(timeInterval)
            print("dateString : \(dateString) || timeInter : \(timeInter)")
            return timeInter
        }
        print("Failed to parse the date string")
        return Double()
    }
    
    public func getFilterData(filterStuct: FilterData, offset: String, limit: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        var start = Double()
        var end = Double()
        
        if filterStuct.startandenddates != "" && filterStuct.startandenddates != nil {
            let nightTime = filterStuct.startandenddates.components(separatedBy: "-")
            let firstdate = "\(nightTime.first ?? "")"
            let lastdate = "\(nightTime.last ?? "")"
            
            /*print("startandenddates:\(filterStuct.startandenddates) firstdate:\(firstdate) lastdate:\(lastdate) ")
            
            
            let dfmatter = DateFormatter()
            dfmatter.dateFormat="EEE, dd MMM yyyy hh:mm a"
            //dfmatter.timeZone = TimeZone(abbreviation: "GMT+0:00")
            //before "time_region"
            dfmatter.timeZone = TimeZone.current
         //   dfmatter.locale = Locale(identifier: "en_US_POSIX")

            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "yyyy-MM-dd"
           // outputFormatter.timeZone = TimeZone(abbreviation: "GMT+0:00")
            //before "time_region"
            outputFormatter.timeZone = TimeZone.current
           // outputFormatter.locale = Locale(identifier: "en_US_POSIX")

            let startdate = dfmatter.date(from: firstdate)
            let enddate = dfmatter.date(from: lastdate)
            let resultString1 = outputFormatter.string(from: startdate ?? Date())
            let resultString2 = outputFormatter.string(from: enddate ?? Date())
            let startdate1 = outputFormatter.date(from: resultString1)
            let enddate1 = outputFormatter.date(from: resultString2)
            print("startdate1 : \(startdate1)")
            print("enddate1 : \(enddate1)")
            let startdateStamp:TimeInterval = startdate1!.timeIntervalSince1970
            let enddateStamp:TimeInterval = enddate1!.timeIntervalSince1970
            let startdateSt:Int = Int(startdateStamp)
            let enddateSt:Int = Int(enddateStamp)*/
//            start = startdateSt
//            end = enddateSt
            start = getTimeInterValInDate(firstdate)
            end = getTimeInterValInDate(lastdate)
        }
        var parameter = [String: Any]()
        if filterStuct.user_id != "" {
            parameter = ["user_id":filterStuct.user_id!, "search_key":filterStuct.search_key!, "lat":filterStuct.lat!, "lon":filterStuct.lon!,"price_range":filterStuct.price_range!, "offset":offset, "limit":limit, "searchtype": filterStuct.searchtype!,"list": filterStuct.list_id!,"category": self.convertIntoJSONString(arrayObject: filterStuct.category_type ?? [String]()) ?? "","check_in":start,"check_out":end,"searchval": filterStuct.searchVal!]
        } else {
            parameter = ["search_key":filterStuct.search_key!, "lat":filterStuct.lat!, "lon":filterStuct.lon!, "price_range":filterStuct.price_range!, "offset":offset, "limit":limit, "searchtype": filterStuct.searchtype!,"list": filterStuct.list_id ?? "","category": self.convertIntoJSONString(arrayObject: filterStuct.category_type ?? [String]()) ?? "1","check_in":start,"check_out":end,"searchval": filterStuct.searchVal!]
        }
    print(parameter)
        ParsingFunction().postDataCall(subURl: Get_search, params: parameter, onSuccess: { (result) in
            let rootclass = FilterModel.init(fromJson: result)
            self.filterData = rootclass
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
    
    func convertIntoJSONString(arrayObject: [String]) -> String? {
        do {
            let jsonData: Data = try JSONSerialization.data(withJSONObject: arrayObject, options: [])
            if  let jsonString = NSString(data: jsonData, encoding: String.Encoding.utf8.rawValue) {
                return jsonString as String
            }
            
        } catch let error as NSError {
            print("Array convertIntoJSON - \(error.description)")
        }
        return nil
    }
}
