//
//  Persistence.swift
//  Registration_Form_CoreData
//
//  Created by Meghana IOS on 03/12/26.
//


import CoreData

@objc(RegistrationEntity1)
final class RegistrationEntity1: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var createdAt: Date
    @NSManaged var photoData: Data?
    @NSManaged var firstName: String
    @NSManaged var middleName: String
    @NSManaged var lastName: String
    @NSManaged var dob: Date
    @NSManaged var genderRaw: String
    @NSManaged var email: String
    @NSManaged var phoneNumber: String
    @NSManaged var addressLine1: String
    @NSManaged var addressLine2: String
    @NSManaged var addressLine3: String
    @NSManaged var city: String
    @NSManaged var state: String
    @NSManaged var countryRaw: String
    @NSManaged var customCountry: String
    @NSManaged var pincode: String
}


extension RegistrationEntity1 {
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

    func apply(_ p: Registrationform) {
        id = p.id
        photoData = p.photoData
        firstName = p.firstName
        middleName = p.middleName
        lastName = p.lastName
        dob = p.dob
        genderRaw = p.gender.rawValue
        email = p.email
        phoneNumber = p.phoneNumber
        addressLine1 = p.addressLine1
        addressLine2 = p.addressLine2
        addressLine3 = p.addressLine3
        city = p.city
        state = p.state
        countryRaw = p.country.rawValue
        customCountry = p.customCountry
        pincode = p.pincode
    }
}

// MARK: - Persistence controller

struct PersistenceController {
    static let shared = PersistenceController()

    @MainActor
    static let preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext

        let sample = RegistrationEntity1(context: viewContext)
        sample.createdAt = Date()
        sample.apply(
            Registrationform(
                id: UUID(),
                photoData: nil,
                firstName: "Meghana",
                middleName: "",
                lastName: "GS",
                dob: Calendar.current.date(byAdding: .year, value: -23, to: Date()) ?? Date(),
                gender: .female,
                email: "meghana@gmail.com",
                phoneNumber: "8660153547",
                addressLine1: "6070 house number",
                addressLine2: "Karenahalli",
                addressLine3: "",
                city: "Bangaluru",
                state: "Karnataka",
                country: .india,
                customCountry: "",
                pincode: "561203"
            )
        )

        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(
            name: "Registration_Form_CoreData",
            managedObjectModel: Self.model
        )

        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergePolicy.mergeByPropertyObjectTrump
    }

    // MARK: - Model defined in code (no .xcdatamodeld needed)

    private static let model: NSManagedObjectModel = {
        let entity = NSEntityDescription()
        entity.name = "RegistrationEntity1"
        entity.managedObjectClassName = NSStringFromClass(RegistrationEntity1.self)

        func attribute(_ name: String, _ type: NSAttributeType, optional: Bool = false) -> NSAttributeDescription {
            let a = NSAttributeDescription()
            a.name = name
            a.attributeType = type
            a.isOptional = optional
            if type == .stringAttributeType { a.defaultValue = "" }
            return a
        }

        let photo = attribute("photoData", .binaryDataAttributeType, optional: true)
        photo.allowsExternalBinaryDataStorage = true

        entity.properties = [
            attribute("id", .UUIDAttributeType),
            attribute("createdAt", .dateAttributeType),
            photo,
            attribute("firstName", .stringAttributeType),
            attribute("middleName", .stringAttributeType),
            attribute("lastName", .stringAttributeType),
            attribute("dob", .dateAttributeType),
            attribute("genderRaw", .stringAttributeType),
            attribute("email", .stringAttributeType),
            attribute("phoneNumber", .stringAttributeType),
            attribute("addressLine1", .stringAttributeType),
            attribute("addressLine2", .stringAttributeType),
            attribute("addressLine3", .stringAttributeType),
            attribute("city", .stringAttributeType),
            attribute("state", .stringAttributeType),
            attribute("countryRaw", .stringAttributeType),
            attribute("customCountry", .stringAttributeType),
            attribute("pincode", .stringAttributeType)
        ]

        let model = NSManagedObjectModel()
        model.entities = [entity]
        return model
    }()
}
