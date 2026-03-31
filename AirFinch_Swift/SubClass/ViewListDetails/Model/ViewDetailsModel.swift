
import Foundation
import SwiftyJSON

class ViewDetailsModel {

    var result : viewDetailsResut!
    var status : Bool!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        let resultJson = json["result"]
        if !resultJson.isEmpty{
            result = viewDetailsResut(fromJson: resultJson)
        }
        status = json["status"].boolValue
    }
}
class viewDetailsResut{

    var accommodates : Int!
    var address : String!
    var amenities : [AmenitiesModel]!
    var availability : [Availability]!
    var bookedDates : [BookedDate]!
    var averageRating : String!
    var bathrooms : Int!
    var bedrooms : Int!
    var review : ReviewModel!
    var similarListing : [ExploreListing]!
    var calendar : [CalendarBlockModel]!

    var beds : Int!
    var cancellationId : Int!
    var cancellationPolicy : String!
    var cancellationType : String!
    var cleaningfees : Int!
    var currency : String!
    var currencyCode : String!
    var descriptionField : String!
    var durationType : String!
    var hoursAvailabletime : [HoursAvailabletime]!
    var endDate : Int!
    var homeRules : String!
    var hostAddress : String!
    var hostCity : String!
    var hostDescription : String!
    var hostId : Int!
    var hostImage : String!
    var hostName : String!
    var hostState : String!
    var instantBook : Bool!
    var lat : Float!
    var liked : String!
    var listCurrency : String!
    var listCurrencyCode : String!
    var listId : Int!
    var listName : String!
    var listPhotos : [ListPhoto]!
    var lon : Float!
    var maximumStay : Int!
    var memberFrom : String!
    var minimumStay : Int!
    var nightAvailabletime : String!
    var price : Float!
    var productUrl : String!
    var propertyType : String!
    var report : Bool!
    var reportId : String!
    var roomType : String!
    var safetyFeatures : [AmenitiesModel]!
    var securityDeposit : String!
    var servicefees : Int!
    var startDate : Int!
    var totalReviews : String!
    var videoUrl : String!
    var weekendFee : String!
    var weekendFeeStatus : String!
    var category_name : String!
    var category_image : String!
    
    //Minimum Rental Price
    var minimum_rental : Double!
    var admin_minimum_rental_price : Double!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        calendar = [CalendarBlockModel]()
        let calendarArray = json["calendar"].arrayValue
        for calendarJson in calendarArray{
            let value = CalendarBlockModel(fromJson: calendarJson)
            calendar.append(value)
        }
        accommodates = json["accommodates"].intValue
        category_name = json["category_name"].stringValue
        category_image = json["category_image"].stringValue
        address = json["address"].stringValue
        amenities = [AmenitiesModel]()
        let amenitiesArray = json["amenities"].arrayValue
        for amenitiesJson in amenitiesArray{
            let value = AmenitiesModel(fromJson: amenitiesJson)
            amenities.append(value)
        }
        availability = [Availability]()
        let availabilityArray = json["availability"].arrayValue
        for availabilityJson in availabilityArray{
            let value = Availability(fromJson: availabilityJson)
            availability.append(value)
        }
        bookedDates = [BookedDate]()
        let bookedDatesArray = json["booked_dates"].arrayValue
        for availabilityJson in bookedDatesArray{
            let value = BookedDate(fromJson: availabilityJson)
            bookedDates.append(value)
        }
        averageRating = json["average_rating"].stringValue
        bathrooms = json["bathrooms"].intValue
        bedrooms = json["bedrooms"].intValue
        beds = json["beds"].intValue
        cancellationId = json["cancellation_id"].intValue
        cancellationPolicy = json["cancellation_policy"].stringValue
        cancellationType = json["cancellation_type"].stringValue
        cleaningfees = json["cleaningfees"].intValue
        currency = json["currency"].stringValue
        currencyCode = json["currency_code"].stringValue
        descriptionField = json["description"].stringValue
        durationType = json["duration_type"].stringValue
        endDate = json["end_date"].intValue
        homeRules = json["home_rules"].stringValue
        hostAddress = json["host_address"].stringValue
        hostCity = json["host_city"].stringValue
        hostDescription = json["host_description"].stringValue
        hostId = json["host_id"].intValue
        hostImage = json["host_image"].stringValue
        hostName = json["host_name"].stringValue
        hostState = json["host_state"].stringValue
        instantBook = json["instant_book"].boolValue
        lat = json["lat"].floatValue
        liked = json["liked"].stringValue
        listCurrency = json["list_currency"].stringValue
        listCurrencyCode = json["list_currency_code"].stringValue
        listId = json["list_id"].intValue
        listName = json["list_name"].stringValue
        listPhotos = [ListPhoto]()
        let listPhotosArray = json["list_photos"].arrayValue
        for listPhotosJson in listPhotosArray{
            let value = ListPhoto(fromJson: listPhotosJson)
            listPhotos.append(value)
        }
        lon = json["lon"].floatValue
        maximumStay = json["maximum_stay"].intValue
        memberFrom = json["member_from"].stringValue
        minimumStay = json["minimum_stay"].intValue
        nightAvailabletime = json["night_availabletime"].stringValue
        price = json["price"].floatValue
        productUrl = json["product_url"].stringValue
        propertyType = json["property_type"].stringValue
        report = json["report"].boolValue
        reportId = json["report_id"].stringValue
        let reviewJson = json["review"]
        if !reviewJson.isEmpty{
            review = ReviewModel(fromJson: reviewJson)
        }
        roomType = json["room_type"].stringValue
        safetyFeatures = [AmenitiesModel]()
        let safetyFeaturesArray = json["safety_features"].arrayValue
        for safetyFeaturesJson in safetyFeaturesArray{
            let value = AmenitiesModel(fromJson: safetyFeaturesJson)
            safetyFeatures.append(value)
        }
        securityDeposit = json["security_deposit"].stringValue
        servicefees = json["servicefees"].intValue
        startDate = json["start_date"].intValue
        totalReviews = json["total_reviews"].stringValue
        videoUrl = json["video_url"].stringValue
        weekendFee = json["weekend_fee"].stringValue
        weekendFeeStatus = json["weekend_fee_status"].stringValue
        similarListing = [ExploreListing]()
        let similarListingArray = json["similar_listing"].arrayValue
        for similarListingJson in similarListingArray{
            let value = ExploreListing(fromJson: similarListingJson)
            similarListing.append(value)
        }
        hoursAvailabletime = [HoursAvailabletime]()
        let hoursAvailabletimeArray = json["hours_availabletime"].arrayValue
        for hoursAvailabletimeJson in hoursAvailabletimeArray{
            let value = HoursAvailabletime(fromJson: hoursAvailabletimeJson)
            hoursAvailabletime.append(value)
        }
        //Minimum Rental Price
        minimum_rental = json["minimum_rental"].doubleValue
        admin_minimum_rental_price = json["admin_minimum_rental_price"].doubleValue
    }
}


class Availability {

    var enddate : Int!
    var startdate : Int!

    init(enddate : Int? = 0, startdate : Int? = 0) {
        self.enddate = enddate
        self.startdate = startdate

    }
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        enddate = json["enddate"].intValue
        startdate = json["startdate"].intValue
    }
}

class ReviewModel{

    var reviewDate : Int!
    var reviewerId : Int!
    var reviewerImage : String!
    var reviewerName : String!
    var userReview : String!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        reviewDate = json["review_date"].intValue
        reviewerId = json["reviewer_id"].intValue
        reviewerImage = json["reviewer_image"].stringValue
        reviewerName = json["reviewer_name"].stringValue
        userReview = json["user_review"].stringValue
    }
}

//class SimilarListingModel{
//
//    var accommodates : Int!
//    var averageRating : Int!
//    var bedrooms : Int!
//    var beds : Int!
//    var currency : String!
//    var descriptionField : String!
//    var durationType : String!
//    var hostId : Int!
//    var hostImage : String!
//    var hostName : String!
//    var lat : Float!
//    var liked : String!
//    var listCurrency : String!
//    var listId : Int!
//    var listName : String!
//    var listPhotos : [ListPhoto]!
//    var lon : Float!
//    var price : Int!
//    var propertyType : String!
//    var roomType : String!
//    var totalReviews : Int!
//
//    /**
//     * Instantiate the instance using the passed json values to set the properties values
//     */
//    init(fromJson json: JSON!){
//        if json.isEmpty{
//            return
//        }
//        accommodates = json["accommodates"].intValue
//        averageRating = json["average_rating"].intValue
//        bedrooms = json["bedrooms"].intValue
//        beds = json["beds"].intValue
//        currency = json["currency"].stringValue
//        descriptionField = json["description"].stringValue
//        durationType = json["duration_type"].stringValue
//        hostId = json["host_id"].intValue
//        hostImage = json["host_image"].stringValue
//        hostName = json["host_name"].stringValue
//        lat = json["lat"].floatValue
//        liked = json["liked"].stringValue
//        listCurrency = json["list_currency"].stringValue
//        listId = json["list_id"].intValue
//        listName = json["list_name"].stringValue
//        listPhotos = [ListPhoto]()
//        let listPhotosArray = json["list_photos"].arrayValue
//        for listPhotosJson in listPhotosArray{
//            let value = ListPhoto(fromJson: listPhotosJson)
//            listPhotos.append(value)
//        }
//
//        lon = json["lon"].floatValue
//        price = json["price"].intValue
//        propertyType = json["property_type"].stringValue
//        roomType = json["room_type"].stringValue
//        totalReviews = json["total_reviews"].intValue
//    }
//}
class HoursAvailabletime {

    var time : String!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        time = json["time"].stringValue
    }
}
class BookedDate {
    var enddate : Int!
    var hoursAvailabletime : [HoursAvailabletime]!
    var startdate : Int!
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        enddate = json["enddate"].intValue
        hoursAvailabletime = [HoursAvailabletime]()
        let hoursAvailabletimeArray = json["hours_availabletime"].arrayValue
        for hoursAvailabletimeJson in hoursAvailabletimeArray{
            let value = HoursAvailabletime(fromJson: hoursAvailabletimeJson)
            hoursAvailabletime.append(value)
        }
        startdate = json["startdate"].intValue
    }
}
