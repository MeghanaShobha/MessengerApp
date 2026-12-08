//
//  Registrationform.swift
//  Registration_Form
//
//  Created by Meghana IOS on 01/12/26.
//

import SwiftUI
import PhotosUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

enum Gender: String, CaseIterable, Identifiable {
    case unselected = "Select Gender"
    case male = "Male"
    case female = "Female"
    case nonBinary = "Non-Binary"
    case preferNotToSay = "Prefer Not to Say"
    
    var id:String { rawValue }
}

enum CountryOption: String,CaseIterable, Identifiable {
    case unselected = "Select Country"
    case india = "India"
    case usa = "USA"
    case australia = "Australia"
    case newZealand = "New Zealand"
    case others = "Others"
    
    var id:String { rawValue }
}

struct Registrationform: Identifiable{
    let id : UUID
    var photoData: Data?
    var firstName: String
    var middleName: String
    var lastName: String
    var dob: Date
    var gender:Gender
    var email: String
    var phoneNumber:String
    var addressLine1: String
    var addressLine2: String
    var addressLine3: String
    var city: String
    var state: String
    var country: CountryOption
    var customCountry: String
    var pincode: String
    
    var fullName:String{
        [firstName,middleName,lastName]
            .map{$0.trimmingCharacters(in: .whitespacesAndNewlines)}
            .filter{!$0.isEmpty}
            .joined(separator: " ")
    }
    var resolvedCountry: String {
        country == .others ? customCountry : country.rawValue
    }
    var age: Int {
        Calendar.current.dateComponents([.year], from: dob, to: Date()).year ?? 0
    }
    var fullAddress: String{
        [addressLine1,addressLine2,addressLine3,city,state,resolvedCountry,pincode]
            .map{$0.trimmingCharacters(in: .whitespacesAndNewlines)}
            .filter{!$0.isEmpty}
            .joined(separator: ", ")
    }
    
}
struct Registrationform1: View {
    private enum ActiveTab: String,CaseIterable, Identifiable {
        case form = "Registration"
        case list = "Saved Profiles"
            
        var id: String {rawValue}
    }
    private let accent = LinearGradient(colors: [Color.blue, Color.purple], startPoint: .leading, endPoint: .trailing )
    
        @State private var activeTab: ActiveTab = .form
        @State private var profiles: [Registrationform] = []
        
        @State private var editingProfileID: UUID?
        @State private var profileToDelete: Registrationform?
        @State private var showDeleteAlert = false
        
        @State private var selectedItem: PhotosPickerItem?
        @State private var photoData : Data?
        @State private var selectedImage : Image?
        @State private var showPhotoEditor = false
        
        @State private var firstName = ""
        @State private var middleName = ""
        @State private var lastName = ""
        @State private var dob = Calendar.current.date(byAdding: .year, value: -20, to: Date()) ?? Date()
        @State private var gender: Gender = .unselected
        
        @State private var email = ""
        @State private var phoneNumber = ""
        
        @State private var addressLine1 = ""
        @State private var addressLine2 = ""
        @State private var addressLine3 = ""
        @State private var city = ""
        @State private var state = ""
        @State private var country: CountryOption = .unselected
        @State private var customCountry = ""
        @State private var pincode = ""
        
        @State private var hasAttemptedSubmit: Bool = false
        @State private var statusBanner: String?
     
    
        var body: some View {
            NavigationStack{
                    VStack(spacing: 12){
                        Picker("view", selection:$activeTab){
                            Text(editingProfileID == nil ? "Register": "EditProfile")
                                .tag(ActiveTab.form)
                            Text("Saved(\(profiles.count))")
                                .tag(ActiveTab.list)
                        }
                        .pickerStyle(.segmented)
                        .padding(6)
                        .background(.regularMaterial,in: RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal)
                        .padding(.top,8)
                        
                        if activeTab == .form {
                            registrationForm
                        }else{
                            savedProfilesList
                    }
                }
                    .background{
                        Color.clear
                            .overlay(
                                Image("plainbackground")
                                    .resizable()
                                    .scaledToFill()
                            )
                            .clipped()
                            .ignoresSafeArea()
                    }
                    .navigationTitle(
                        activeTab == .list ? "Saved Registration" : (editingProfileID == nil ? "Registration Form" : "Edit Registration")
                    )
                    .toolbar{
                        if activeTab == .form{
                            ToolbarItem(placement: .automatic){
                                Button(editingProfileID == nil ? "Clear":"Cancel Edit",role: .destructive){
                                    resetForm()
                            }
                        }
                    }
                }
            }
            .task(id: selectedItem) {
                guard let selectedItem,
                      let data = try? await selectedItem.loadTransferable(type: Data.self)
                else { return }

                photoData = data
                selectedImage = makeImage(from: data)
            }
            .sheet(isPresented: $showPhotoEditor) {
                #if canImport(UIKit)
                if let currentData = photoData {
                    PhotoEditorView(imageData: currentData) { editedData in
                        photoData = editedData
                        selectedImage = makeImage(from: editedData)
                    }
                }
                #endif
            }
            .alert(
                "Delete Registration",
                isPresented: $showDeleteAlert,
                presenting: profileToDelete
            ){ profile in
                Button("Delete",role:.destructive){
                    deleteProfile(profile)
                }
                Button("Cancel",role: .cancel){
                    profileToDelete = nil
                }
                }message : { profile in
                    Text("Are you sure you want to delete \(profile.fullName)?")
                }
            }
            
    private var registrationForm: some View {
        ScrollView{
            VStack(spacing: 16) {
                if let statusBanner{
                    Label(statusBanner, systemImage: "checkmark.circle.fill")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.green)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                }
                sectionCard("Profile Photo (Optional)", icon: "camera.fill") {
                    HStack(spacing:16){
                        ZStack{
                            if let selectedImage{
                                selectedImage
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 84, height: 84)
                                    .clipShape(Circle())
                            }else{
                                Image(systemName: "person.crop.circle.fill")
                                    .resizable()
                                    .frame(width: 84,height: 84)
                                    .foregroundStyle(.secondary)
                            }
                        }
                       
                        VStack(alignment: .leading, spacing: 10) {

                            PhotosPicker(selection: $selectedItem, matching: .images) {
                                Label(
                                    selectedImage == nil ? "Upload photo" : "Change photo",
                                    systemImage: "photo.on.rectangle"
                                )
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)

                            if photoData != nil {
                                Button {
                                    showPhotoEditor = true
                                } label: {
                                    Label("Edit photo", systemImage: "slider.horizontal.3")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(.blue)
                            }

                            if photoData != nil || selectedImage != nil {
                                Button(role: .destructive) {
                                    removePhoto()
                                } label: {
                                    Label("Remove photo", systemImage: "trash")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.bordered)
                                .tint(.red)
                            }
                        }
                        .frame(maxWidth: 200, alignment: .leading)
                        Spacer(minLength: 0)
                    }
                }
                
                sectionCard("Personal Details", icon: "person.fill"){
                    validatedTextField(
                        label: "First Name *",
                        placeholder:"Enter first name",
                        text: $firstName,
                        error:firstNameError,
                        
                    )
                    
                    validatedTextField(
                        label: "Middle Name",
                        placeholder: "Enter middle name (optional)",
                        text: $middleName,
                        error:middleNameError
                    )
                    
                    validatedTextField(
                        label:"Last Name *",
                        placeholder: "Enter last name",
                        text: $lastName,
                        error:lastNameError
                    )
                    
                    VStack(alignment: .leading, spacing: 4) {
                        DatePicker("Date of Birth *",selection: $dob, in: ...Date(), displayedComponents: .date)
                            .foregroundStyle(.primary)
                        HStack{
                            Text("Age")
                                .foregroundStyle(.primary)
                            Spacer()
                            Text("\(calculateAge) years")
                                .foregroundStyle(dobError == nil ? Color.primary : Color.red)
                        }
                        
                        if let dobError{
                            errorText(dobError)
                        }
                    }
                    VStack(alignment: .leading, spacing: 6){
                        HStack{
                            Text("Gender *")
                                .foregroundStyle(.primary)
                            Spacer()
                            Picker("Gender", selection: $gender) {
                                ForEach(Gender.allCases) {option in Text(option.rawValue).tag(option)
                                }
                            }
                            .pickerStyle(.menu)
                        }
                        if let genderError{
                            errorText(genderError)
                        }
                    }
                }
                
                
                sectionCard("Contact Details", icon: "phone.fill") {
                    validatedTextField(
                        label:"Email ID *",
                        placeholder: "name@gmail.com",
                        text: $email,
                        error:emailError
                    )
                    validatedTextField(
                        label: "Phone Number *",
                        placeholder: "+91 1803821869",
                        text: $phoneNumber,
                        error: phoneError
                    )
                }
                
                sectionCard(
                    "Address Details",
                    icon: "mappin.and.ellipse",
                    footer: "Fields marked with * are mandatory"
                    
                ) {
                    validatedTextField(
                        label: "Address line 1 *",
                        placeholder: "House / flat / building",
                        text: $addressLine1,
                        error: addressLine1Error
                    )
                    
                    validatedTextField(
                        label: "Address line 2 ",
                        placeholder: "Street/Area (optional)",
                        text: $addressLine2,
                        error: nil
                        
                    )
                    validatedTextField(
                        label: "Address line 3 ",
                        placeholder: "Landmark (optional)",
                        text: $addressLine3,
                        error: nil
                        
                    )
                    
                    validatedTextField(
                        label: "City *",
                        placeholder : "Enter City",
                        text: $city,
                        error: cityError
                    )
                    
                    validatedTextField(
                        label: "State *",
                        placeholder : "Enter State",
                        text: $state,
                        error : stateError
                    )
                    
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Country *")
                            Spacer()
                            Picker("Country", selection: $country) {
                                ForEach(CountryOption.allCases) { option in
                                    Text(option.rawValue).tag(option)
                                }
                            }
                            .pickerStyle(.menu)
                        }
                        if let countryError {
                            errorText(countryError)
                        }
                    }

                    if country == .others {
                        validatedTextField(
                            label: "Specify Country *",
                            placeholder: "Enter country name",
                            text: $customCountry,
                            error: customCountryError
                        )
                    }

                    validatedTextField(
                        label: "Pincode / Postal Code *",
                        placeholder: country == .india ? "6-digit PIN (e.g. 560001)" : "Enter postal code",
                        text: $pincode,
                        error: pincodeError
                    )
                }

                Button {
                    submitForm()
                } label: {
                    Text(editingProfileID == nil ? "Submit Registration" : "Update Registration")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .foregroundStyle(.white)
                        .background(.blue, in: RoundedRectangle(cornerRadius: 14))
                        
                }
                .buttonStyle(.plain)
                .padding(.bottom, 24)
            }
            .padding(.horizontal)
            .padding(.top, 4)
        }
        .scrollDismissesKeyboard(.interactively)
    }
    
        private var savedProfilesList: some View {
            Group{
                if profiles.isEmpty {
                    VStack(spacing:12){
                        Image(systemName: "person.text.rectangle")
                            .font(.system(size: 48))
                            .foregroundStyle(.secondary)
                        Text("noRegistrations yet")
                            .font(.headline)
                        Text("Submit the regiistration form to view, edit, or delete saved profiles.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Button("Create Registration"){
                            activeTab = .form
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding(24)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
                    .padding()
                    .frame(maxWidth: .infinity,maxHeight: .infinity)
                }else{
                    ScrollView{
                        LazyVStack(spacing:16){
                            ForEach(profiles){ profile in
                                profileCard(profile)
                            }
                        }
                        .padding()
                    }
                }
            }
        }
        
        private func profileCard(_ profile: Registrationform) -> some View {
            VStack(alignment: .leading, spacing: 12){
                HStack(spacing: 14){
                    if let data = profile.photoData,let image = makeImage(from: data){
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 52, height: 52)
                            .clipShape(Circle())
                    }else{
                        Image(systemName : "person.crop.circle.fill")
                            .resizable()
                            .frame(width: 52,height: 52)
                            .foregroundStyle(.secondary)
                    }
                    VStack(alignment: .leading, spacing: 4){
                        Text(profile.fullName)
                            .font(.headline)
                        
                        Text("\(profile.age) yrs \(profile.gender.rawValue)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        
                        Text("\(profile.email) \(profile.phoneNumber)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        Text("\(profile.city), \(profile.state), \(profile.resolvedCountry) - \(profile.pincode)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                    }
                    Spacer()
                }
                Divider()
                
                detailRow(icon: "calendar",
                          text: profile.dob.formatted(date: .abbreviated, time: .omitted))
                detailRow(icon: "envelope", text: profile.email)
                detailRow(icon: "phone", text: profile.phoneNumber)
                detailRow(icon: "mappin.and.ellipse", text: profile.fullAddress)
                
                Divider()
                
                
                HStack {
                    Spacer()
                    Button {
                        startEditing(profile)
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }
                    .buttonStyle(.bordered)
                    
                    Button(role: .destructive) {
                        confirmDelete(profile)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                    .buttonStyle(.bordered)
                }
            }
            .padding()
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18))
            .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 3)
        }
    
        private func sectionCard<Content: View>(
            _ title: String,
            icon: String,
            footer: String? = nil,
            @ViewBuilder content: () -> Content
        ) -> some View {
            VStack(alignment: .leading, spacing: 14) {
                Label(title, systemImage: icon)
                    .font(.headline)
                    .foregroundStyle(.blue)
                
                content()
                
                if let footer {
                    Text(footer)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18))
            .shadow(color: .black.opacity(0.12), radius: 6, x: 0, y: 3)
        }
    
    private func detailRow(icon: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(.blue)
                .frame(width: 20)
            Text(text)
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }
 
            private func validatedTextField(
                label: String,
                placeholder: String,
                text: Binding<String>,
                error: String?
            ) -> some View {
                VStack(alignment: .leading, spacing: 4){
                    Text(label)
                        .foregroundStyle(.primary)
                    
                    TextField("", text: text, prompt: Text(placeholder))
                        .labelsHidden()
                        .padding(12)
                        .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(error == nil ? Color.clear : Color.red.opacity(0.7), lineWidth: 1)
                        )

                    if let error {
                        errorText(error)
                    }
                }
            }

            private func errorText(_ message: String) -> some View {
                Text(message)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
            
            private var calculateAge: Int {
                Calendar.current.dateComponents([.year], from: dob, to: Date()).year ?? 0
            }
            
            private var firstNameError: String? {
                guard hasAttemptedSubmit else { return nil }
                let value = firstName.trimmed
                if value.isEmpty {
                    return "First name is required"
                };if value.count < 2{ return "First name must be at least 2 characters"}
                if !matches(value, pattern: #"^[\p{L} .'-]+$"#){
                    return "First name can only contain letters"
                }
                return nil
            }
            
            private var middleNameError : String? {
                guard hasAttemptedSubmit else { return nil }
                let value = middleName.trimmed
                if value.isEmpty {
                    return nil
                }
                if !matches(value, pattern: #"^[\p{L} .'-]+$"#){
                    return "Middle name can only contain letters"
                }
                return nil
            }
            
            private var lastNameError: String? {
                guard hasAttemptedSubmit else { return nil }
                let value = lastName.trimmed
                if value.isEmpty { return "Last name is required." }
                if value.count < 2 { return "Last name must be at least 2 characters." }
                if !matches(value, pattern: #"^[\p{L} .'-]+$"#) {
                    return "Last name can only contain letters."
                }
                return nil
            }
            
            private var dobError:String?{
                guard hasAttemptedSubmit else { return nil }
                if dob > Date(){
                    return "Date of birth cannot be in the future"
                }
                if calculateAge > 120{
                    return "please enter a valid date of birth"
                }
                return nil
            }
            
            private var genderError: String? {
                guard hasAttemptedSubmit else { return nil }
                return gender == .unselected ? "Please select your gender" : nil
            }
            
            private var emailError: String?{
                guard hasAttemptedSubmit else {
                    return nil
                }
                let value = email.trimmed
                if value.isEmpty {
                    return "email is required"
                }
                if !matches(value, pattern:
                                #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#){
                    return "please enter a valid email id"
                }
                return nil
            }
            
            private var phoneError: String? {
                guard hasAttemptedSubmit else { return nil }
                let value = phoneNumber.trimmed
                if value.isEmpty { return "Phone number is required." }

                let stripped = value.replacingOccurrences(of: #"[\s\-\(\)]"#, with: "", options: .regularExpression)
                let digitsOnly = stripped.hasPrefix("+") ? String(stripped.dropFirst()) : stripped

                guard digitsOnly.allSatisfy(\.isNumber), (10...15).contains(digitsOnly.count) else {
                    return "Enter a valid phone number."
                }
                    return nil
            }
            private var addressLine1Error: String?{
                guard hasAttemptedSubmit else {
                    return nil
                }
                let value = addressLine1.trimmingCharacters(in: .whitespacesAndNewlines)
                if value.isEmpty { return "Address Line 1 is required." }
                if value.count < 5 { return "Address Line 1 must be at least 5 characters." }
                return nil
            }
            private var cityError: String? {
                guard hasAttemptedSubmit else {
                    return nil
                }
                let value = city.trimmed
                if value.isEmpty { return "City is required." }
                if !matches(value, pattern: #"^[\p{L} .'-]{2,}$"#){
                    return "please enter a valid city name"
                }
                return nil
            }
            private var stateError: String?{
                guard hasAttemptedSubmit else {
                    return nil
                }
                let value = state.trimmed
                if value.isEmpty { return "State is required." }
                if !matches(value, pattern: #"^[\p{L} .'-]{2,}$"#){
                    return "please enter a valid state name"
                }
                return nil
            }
            
            private var countryError: String?{
                guard hasAttemptedSubmit else {
                    return nil
                }
                return country == .unselected ? "select your Country" : nil
            }
            
            private var customCountryError: String?{
                guard hasAttemptedSubmit,country == .others else {
                    return nil
                }
                let value = customCountry.trimmed
                if value.isEmpty {
                    return "please enter your country name"
                }
                return nil
            }
            
            private var pincodeError: String?{
                guard hasAttemptedSubmit else {
                    return nil
                }
                let value = pincode.trimmed
                if value.isEmpty {
                    return "please enter your pincode"
                }
                if country == .india{
                    if !matches(value, pattern: #"^[1-9]\d{5}$"#){
                        return "please enter a valid 6 digit pincode"
                    }
                }else if !matches(value, pattern: #"^[A-Za-z0-9 -]{4,10}$"#){
                    return "postal code must be 4-10 letters of digits"
                }
                return nil
            }
            private var isFormValid: Bool{
                [
                    firstNameError,
                    middleNameError,
                    lastNameError,
                    dobError,
                    genderError,
                    emailError,
                    phoneError,
                    addressLine1Error,
                    cityError,
                    stateError,
                    countryError,
                    customCountryError,
                    pincodeError
                ].allSatisfy{$0 == nil}
            }
            private func submitForm(){
                hasAttemptedSubmit = true
                statusBanner = nil
                
                guard isFormValid else {
                    return
                }
                
                let profile = Registrationform(
                    id: editingProfileID ?? UUID(),
                    photoData: photoData,
                    firstName: firstName.trimmed,
                    middleName: middleName.trimmed,
                    lastName: lastName.trimmed,
                    dob: dob,
                    gender: gender,
                    email: email.trimmed,
                    phoneNumber: phoneNumber.trimmed,
                    addressLine1: addressLine1.trimmed,
                    addressLine2: addressLine2.trimmed,
                    addressLine3: addressLine3.trimmed,
                    city: city.trimmed,
                    state: state.trimmed,
                    country: country,
                    customCountry: customCountry.trimmed,
                    pincode: pincode.trimmed
                )
                
                if let editingID = editingProfileID,
                   let index = profiles.firstIndex(where: {$0.id == editingID}){
                    profiles[index] = profile
                    resetForm()
                    statusBanner = "Registration updated for \(profile.fullName)"
                }else{
                    profiles.insert(profile, at:0)
                    resetForm()
                    statusBanner = "Registration added for \(profile.fullName)"
                }
            }
            private func startEditing(_ profile: Registrationform){
                editingProfileID = profile.id
                photoData = profile.photoData
                selectedImage = profile.photoData.flatMap { makeImage(from: $0) }
                selectedItem = nil
                firstName = profile.firstName
                middleName = profile.middleName
                lastName = profile.lastName
                dob = profile.dob
                gender = profile.gender
                email = profile.email
                phoneNumber = profile.phoneNumber
                addressLine1 = profile.addressLine1
                addressLine2 = profile.addressLine2
                addressLine3 = profile.addressLine3
                city = profile.city
                state = profile.state
                country = profile.country
                customCountry = profile.customCountry
                pincode = profile.pincode
                hasAttemptedSubmit = false
                statusBanner = nil
                activeTab = .form
            }
            
            private func confirmDelete(_ profile: Registrationform){
                profileToDelete  = profile
                showDeleteAlert = true
            }
            
            private func deleteProfile(_ profile: Registrationform){
                profiles.removeAll{$0.id == profile.id}
                if editingProfileID == profile.id{
                    resetForm()
                }
                profileToDelete = nil
            }
            
            private func removePhoto(){
                selectedItem = nil
                photoData = nil
                selectedImage = nil
            }
            
            private func resetForm(){
                editingProfileID = nil
                removePhoto()
                firstName = ""
                middleName = ""
                lastName = ""
                dob = Calendar.current.date(byAdding: .year, value: -20, to: Date()) ?? Date()
                gender = .unselected
                email = ""
                phoneNumber = ""
                addressLine1 = ""
                addressLine2 = ""
                addressLine3 = ""
                city = ""
                state = ""
                country = .unselected
                customCountry = ""
                pincode = ""
                hasAttemptedSubmit = false
                statusBanner = nil
            }
            private func matches(_ value: String,pattern: String) -> Bool {
                value.range(of: pattern, options: .regularExpression) != nil
            }
            private func makeImage(from data : Data) -> Image? {
                #if canImport(UIKit)
                guard let uiImage = UIImage(data: data) else { return nil }
                return Image(uiImage: uiImage)
                #elseif canImport(AppKit)
                guard let nsImage = NSImage(data: data) else { return nil }
                return Image(nsImage: nsImage)
                #else
                return nil
                #endif
            }
            
        }
   
        private extension String{
            var trimmed: String {
                trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
        
        
    


#Preview {
    Registrationform1()
}
