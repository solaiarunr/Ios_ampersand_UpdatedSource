//
//  HSView+UIView.swift
//  HSTaxiUserApp
//
//  Created by APPLE on 14/03/18.
//  Copyright © 2018 APPLE. All rights reserved.
//

import Foundation
import UIKit

extension UIView{
    //MARK: shadow effect
    func elevationEffect() {
        self.layer.masksToBounds = false
        self.layer.shadowOffset = CGSize.init(width: 0, height: 1)
        self.layer.shadowRadius = 1;
        self.layer.shadowOpacity = 0.5;
        self.layer.shadowColor = UIColor(named: "appbg")?.cgColor
    }
    func darkElevationEffect() {
        self.layer.masksToBounds = false
        self.layer.shadowOffset = CGSize.init(width: 1, height: 1)
        self.layer.shadowRadius = 3;
//        self.layer.shouldRasterize = true
        self.layer.shadowOpacity = 1;
        self.layer.shadowColor = UIColor(named: "divider")?.cgColor
    }
    func previewelevationEffect() {
        self.layer.masksToBounds = false
        self.layer.shadowOffset = CGSize.init(width: 0, height: 0)
        self.layer.shadowRadius = 1;
        self.layer.shadowOpacity = 0.5;
        //        self.layer.borderWidth = 1
        //        self.layer.borderColor = TEXT_PRIMARY_COLOR
    }
    func elevationEffectOnBottom() {
        self.layer.masksToBounds = false
        self.layer.shadowOffset = CGSize.init(width: 0, height: 0.5)
        self.layer.shadowRadius = 1;
        self.layer.shadowOpacity = 0.2;
        //        self.layer.borderWidth = 1
        //        self.layer.borderColor = TEXT_PRIMARY_COLOR
    }
    //MARK: round corner radius
    func cornerViewRadius() {
        self.layer.cornerRadius = self.frame.height/2
        self.clipsToBounds = true
    }
    func blurEffect() {
        let darkBlur = UIBlurEffect(style: UIBlurEffect.Style.dark)
        let blurView = UIVisualEffectView(effect: darkBlur)
        blurView.frame = self.bounds
        self.addSubview(blurView)
    }
    //MARK: minimum corner radius
    func cornerViewMiniumRadius() {
        self.layer.cornerRadius = 3
        self.clipsToBounds = true
    }
    //MARK: remove corner radius
    func removeCornerRadius() {
        self.layer.cornerRadius = 0.0
        self.layer.masksToBounds = false
        self.clipsToBounds =  false
    }
    func viewRadius(radius:CGFloat) {
        self.layer.cornerRadius = radius
        self.clipsToBounds = true
    }
    //MARK: apply gradient effect
//    func applyGradient()  {
//        let gradientLayer:CAGradientLayer = CAGradientLayer()
//        gradientLayer.frame.size = self.frame.size
//        gradientLayer.colors = PRIMARY_COLOR
//        gradientLayer.startPoint = CGPoint(x: 0.0, y: 0.2)
//        gradientLayer.endPoint = CGPoint(x: 1.0, y: 0.5)
//        self.layer.addSublayer(gradientLayer)
//        gradientLayer.frame = self.bounds
//    }
    
    func removeGrandient()  {
        self.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
    }
    
    //MARK:Specific corner radius
    func specificCornerRadius(radius:Int)  {
        let rectShape = CAShapeLayer()
        rectShape.bounds = self.frame
        rectShape.position = self.center
        rectShape.path = UIBezierPath(roundedRect: self.bounds, byRoundingCorners: [.topRight , .topLeft, .bottomLeft, .bottomRight], cornerRadii: CGSize(width: radius, height: radius)).cgPath
//        self.layer.backgroundColor = UIColor.green.cgColor
        //Here I'm masking the textView's layer with rectShape layer
        self.layer.mask = rectShape
    }
    
    

    func roundTopCorners(radius: CGFloat) {
            let path = UIBezierPath(roundedRect: self.bounds,
                                    byRoundingCorners: [.topLeft, .topRight],
                                    cornerRadii: CGSize(width: radius, height: radius))
            let mask = CAShapeLayer()
            mask.path = path.cgPath
            self.layer.mask = mask
        }
    
    //MARK: Set border
    func setViewBorder(color:UIColor) {
        self.cornerViewRadius()
        self.layer.borderWidth = 2
        self.layer.borderColor = color.cgColor
    }
    func setViewMinBorder(color:UIColor) {
        self.layer.borderWidth = 0.5
        self.layer.borderColor = color.cgColor

    }
    
}


