//
//  ImgName.swift
//  Mot
//
//  Created by 아라 on 7/29/25.
//

import Foundation

enum ImgName {
    enum TabBar: String {
        case homeEmpty = "HomeEmpty"
        case homeFill = "HomeFill"
        
        case chatEmpty = "ChatEmpty"
        case chatFill = "ChatFill"
        
        case communityEmpty = "CommunityEmpty"
        case communityFill = "CommunityFill"
        
        case profileEmpty = "ProfileEmpty"
        case profileFill = "ProfileFill"
    }
    
    enum Icon: String {
        case age = "Age"
        case height = "Height"
        case people = "People"
        
        case buy = "Buy"
        case hot = "Hot"
        case flower = "Flower"
        case point = "Point"
        case won = "Won"
        
        case info = "Info"
        case distance = "Distance"
        case location = "Location"
    }
    
    enum Button: String {
        case heartEmpty = "HeartEmpty"
        case heartFill = "HeartFill"
        
        case starEmpty = "StarEmpty"
        case starFill = "StarFill"
        
        case scrapEmpty = "ScrapEmpty"
        case scrapFill = "ScrapFill"
        
        case chevronDown = "ChevronDown"
        case sort = "Sort"
        case camera = "Camera"
    }
    
    enum NavigationBar: String {
        case back = "ChevronLeft"
        case setting = "Setting"
        case noti = "Noti"
        case search = "SearchBar"
    }
    
    enum Arrow: String {
        case discount = "DiscountArrow"
        case rightUnder = "RightUnderArrow"
    }
}

@propertyWrapper
struct ImgNameWrapper<T: RawRepresentable> where T.RawValue == String {
    var key: T
    
    var wrappedValue: String {
        return key.rawValue
    }
    
    init(_ key: T) {
        self.key = key
    }
}
