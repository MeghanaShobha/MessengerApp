//
//  RegistrationRecord.swift
//  Registration_Form
//
//  Created by Meghana IOS on 07/12/26.
//

import Foundation
import SwiftData

@Model
final class RegistrationRecord {
    @Attribute(.unique) var id: UUID
    var createdAt: Date

    
    @Attribute(.externalStorage) var photoData: Data?

    var firstName: String
    var middleName: String
    var lastName: String
    var dob: Date
    var genderRaw: String
    var email: String
    var phoneNumber: String
    var addressLine1: String
    var addressLine2: String
    var addressLine3: String
    var city: String
    var state: String
    var countryRaw: String
    var customCountry: String
    var pincode: String

    init(profile: Registrationform) {
        self.id = profile.id
        self.createdAt = Date()
        self.photoData = profile.photoData
        self.firstName = profile.firstName
        self.middleName = profile.middleName
        self.lastName = profile.lastName
        self.dob = profile.dob
        self.genderRaw = profile.gender.rawValue
        self.email = profile.email
        self.phoneNumber = profile.phoneNumber
        self.addressLine1 = profile.addressLine1
        self.addressLine2 = profile.addressLine2
        self.addressLine3 = profile.addressLine3
        self.city = profile.city
        self.state = profile.state
        self.countryRaw = profile.country.rawValue
        self.customCountry = profile.customCountry
        self.pincode = profile.pincode
    }

    func apply(_ profile: Registrationform) {
        photoData = profile.photoData
        firstName = profile.firstName
        middleName = profile.middleName
        lastName = profile.lastName
        dob = profile.dob
        genderRaw = profile.gender.rawValue
        email = profile.email
        phoneNumber = profile.phoneNumber
        addressLine1 = profile.addressLine1
        addressLine2 = profile.addressLine2
        addressLine3 = profile.addressLine3
        city = profile.city
        state = profile.state
        countryRaw = profile.country.rawValue
        customCountry = profile.customCountry
        pincode = profile.pincode
    }

    var model: Registrationform {
        Registrationform(
            id: id,
            photoData: photoData,
            firstName: firstName,
            middleName: middleName,
            lastName: lastName,
            dob: dob,
            gender: Gender(rawValue: genderRaw) ?? .unselected,
            email: email,
            phoneNumber: phoneNumber,
            addressLine1: addressLine1,
            addressLine2: addressLine2,
            addressLine3: addressLine3,
            city: city,
            state: state,
            country: CountryOption(rawValue: countryRaw) ?? .unselected,
            customCountry: customCountry,
            pincode: pincode
        )
    }
}
