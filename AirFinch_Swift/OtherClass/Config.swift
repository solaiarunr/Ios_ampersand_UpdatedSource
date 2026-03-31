//
//  Config.swift
//  AirFinch_Swift
//
//  Created by BTMani on 22/03/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit
import Foundation

//MARK: Google API

let GOOGLE_API_KEY = "AIzaSyDpPC-ibikRKC70WKHLBZRdg23o0j1a21k"
let GOOGLE_CLIENT_KEY = "126664402112-t3e3ic0n2u9mcj006bfe8qg9ssf828io.apps.googleusercontent.com"

//MARK: Default Language
let DEFAULT_LANGUAGE = "English"
let FRENCH_LANGUAGE = "French"
var DEFAULT_CURRENCY = "₱"

/*
 Site URL: https://rbnb.cd/
 Admin Panel URL: https://rbnb.cd/Rbnb@2023/
 User Id: admin@rbnb.com
 Password: 123456
 SOCKET_PORT: 8081
*/

//delete option

let webURL = "https://appservices.hitasoft.in/ampersand/"
let siteurl = "https://appservices.hitasoft.in/ampersand/api/"
let socketurl = "https://appservices.hitasoft.in:8068/"//"https://appservices.hitasoft.in:8081"
let ImageURL = "\(webURL)imageuploadapi.php"
//
//let webURL = "https://tizenow.com/"
//let siteurl = "https://tizenow.com/api/"
//let socketurl = "https://tizenow.com:8081"
//let ImageURL = "\(webURL)imageuploadapi.php"
/*
 Admin Url : https://appservices.hitasoft.in/ampersand/Ampersandph@2023/
 Login Details : admin@ampersandph.com / 123456

 */


let home_Page_URL = "home"
let API_CHANGE_USERIMAGE = "changeuserimage"
let social_login_URL = "sociallogin"
let Get_Message_URL = "getmessages"
let Get_TRIPS_URL = "gettrips"
let Get_saved_lists = "getwishlists"
let Get_user_notification = "getnotifications"
let Get_wish_list_listings = "getwishlistlisting"
let Get_search = "search"
let Get_profile = "profile"
let Edit_profile = "editprofile"
let Get_admin_datas = "adminlistingproperties"
let Help_URL = "help"
let Invite_URL = "sendinvitefriends"
let Admin_URL = "admindata"
let Login_URL = "login"
let MyListingURL = "mylistings"
let ListImageUpload_Url = "imageuploadapi.php"
let createListings_URL = "createlisting"
let getSettings_URL = "getsettings"
let setSettings_URL = "setsettings"
let changePassword_URL = "changepassword"
let CurrencyList_URL = "getcurrencylist"
let ChangeCurrency_URL = "changecurrency"
let ListBookingDetails = "getbookingdetails"
let CheckAvailability_URL = "checkavailability"
let ListDetails_URL = "listdetail"
let CreateWishList_URL = "createwishlist"
let AddandRemoveWishList_URL = "addandremovewishlist"
let GetReportList_URL = "getreportlist"
let Read_Review_URL = "readreview"
let Read_Host_Review_URL = "readhostreview"
let getDashBoard_URL = "dashboard"
let calendar_URL = "calendar"
let reservation_URL = "getreservation"
let Report_Listing_URL = "reportlisting"
let Report_User_URL = "reportuser"
let Signup_URL = "signup"
let Forgot_Password_URL = "forgotpassword"
let type_search_URL = "typesearch"
let change_Reservation_Status_URL = "changereservestatus"
let get_Conversation_URL = "getconversation"
let send_Conversation_URL = "sendconversation"

let API_GET_HOST_COUNTRY = "gethostcountry"
let API_CREATE_HOST_ACCOUNT = "createhostaccount"
let API_CONNECT_HOST_ACCOUNT = "connecthostaccount"
let API_TIME_ZONE = "timezone"
let API_BASE_PRICE = "baseprice"

let API_BOOK_TRIP = "reservationipnprocess"
let API_TRANSACTION_HISTORY = "transactionhistory"
let API_CHANGE_CALENDAR_STATUS = "changecalendarstatus"
let API_CONTACT_HOST = "contacthost"
let API_WRITE_REVIEW = "writereview"
let API_EMAIL_VERIFICATION = "emailverification"
let API_ADD_DEVICE_ID = "adddeviceid"
let API_SIGN_OUT = "pushsignout"

let ACCOUNT_DELETE_API = "deleteaccount"
let LIST_SEARCH = "searchlist"

let CHECK_STATUS = "checkstatus"

let BALLENCE_SHEET_URL = "balancesheet"
let PAY_AMOUNT_URL = "payamount"

// Addon
let MOBILE_LOGIN_URL = "loginwithotp"
let UPLOAD_AUDIO = "\(siteurl)uploadaudio"
let UPLOAD_USER_DOCUMENT = "uploaduserdocuments"

let API_USER_NAME = "Airfinch"
let API_PASSWORD = "0RWK9XM8"
var REST_AUTH: [String : String] = ["api_username": "Airfinch", "api_password": "0RWK9XM8"]

var TIME_REGION: [String : String] = ["time_region": "\(TimeZone.current.identifier)"]
