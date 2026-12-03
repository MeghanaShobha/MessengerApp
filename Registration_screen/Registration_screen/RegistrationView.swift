//
//  RegistrationView.swift
//  Registration_screen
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

// MARK: - Models

enum Gender: String, CaseIterable, Identifiable {
    case unselected = "Select Gender"
    case male = "Male"
    case female = "Female"
    case nonBinary = "Non-Binary"
    case preferNotToSay = "Prefer not to say"

    var id: String { rawValue }
}

enum CountryOption: String, CaseIterable, Identifiable {
    case unselected = "Select Country"
    case india = "India"
    case unitedStates = "United States"
    case unitedKingdom = "United Kingdom"
    case canada = "Canada"
    case australia = "Australia"
    case other = "Other"

    var id: String { rawValue }
}

struct RegistrationProfile: Identifiable, Equatable {
    let id: UUID
    var photoData: Data?
    var firstName: String
    var middleName: String
    var lastName: String
    var dob: Date
    var gender: Gender
    var email: String
    var phoneNumber: String
    var addressLine1: String
    var addressLine2: String
    var addressLine3: String
    var city: String
    var state: String
    var country: CountryOption
    var customCountry: String
    var pincode: String

    var fullName: String {
        [firstName, middleName, lastName]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    var resolvedCountry: String {
        country == .other ? customCountry : country.rawValue
    }

    var age: Int {
        Calendar.current.dateComponents([.year], from: dob, to: Date()).year ?? 0
    }
}

// MARK: - Main View

struct RegistrationView: View {
    private enum ActiveTab: String, CaseIterable, Identifiable {
        case form = "Registration"
        case list = "Saved Profiles"

        var id: String { rawValue }
    }

    @State private var activeTab: ActiveTab = .form
    @State private var profiles: [RegistrationProfile] = []

    // Edit & Delete State
    @State private var editingProfileID: UUID?
    @State private var profileToDelete: RegistrationProfile?
    @State private var showDeleteAlert = false

    // Photo State
    @State private var selectedItem: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var selectedImage: Image?

    // Personal Details
    @State private var firstName = ""
    @State private var middleName = ""
    @State private var lastName = ""
    @State private var dob = Calendar.current.date(byAdding: .year, value: -20, to: Date()) ?? Date()
    @State private var gender: Gender = .unselected

    // Contact Details
    @State private var email = ""
    @State private var phoneNumber = ""

    // Address Details
    @State private var addressLine1 = ""
    @State private var addressLine2 = ""
    @State private var addressLine3 = ""
    @State private var city = ""
    @State private var state = ""
    @State private var country: CountryOption = .unselected
    @State private var customCountry = ""
    @State private var pincode = ""

    // Validation & Feedback
    @State private var hasAttemptedSubmit = false
    @State private var statusBanner: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("View", selection: $activeTab) {
                    Text(editingProfileID == nil ? "Register" : "Edit Profile")
                        .tag(ActiveTab.form)
                    Text("Saved (\(profiles.count))")
                        .tag(ActiveTab.list)
                }
                .pickerStyle(.segmented)
                .padding()

                if activeTab == .form {
                    registrationForm
                } else {
                    savedProfilesList
                }
            }
            .navigationTitle(
                activeTab == .list
                    ? "Saved Registrations"
                    : (editingProfileID == nil ? "Registration Form" : "Edit Registration")
            )
            .toolbar {
                if activeTab == .form {
                    ToolbarItem(placement: .automatic) {
                        Button(editingProfileID == nil ? "Clear" : "Cancel Edit", role: .destructive) {
                            resetForm()
                        }
                    }
                }
            }
        }
        .task(id: selectedItem) {
            guard let selectedItem,
                  let data = try? await selectedItem.loadTransferable(type: Data.self) else {
                return
            }
            photoData = data
            selectedImage = makeImage(from: data)
        }
        .alert(
            "Delete Registration",
            isPresented: $showDeleteAlert,
            presenting: profileToDelete
        ) { profile in
            Button("Delete", role: .destructive) {
                deleteProfile(profile)
            }
            Button("Cancel", role: .cancel) {
                profileToDelete = nil
            }
        } message: { profile in
            Text("Are you sure you want to delete \(profile.fullName)?")
        }
    }

    // MARK: - Registration Form

    private var registrationForm: some View {
        Form {
            if let statusBanner {
                Section {
                    Label(statusBanner, systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                        .font(.subheadline.weight(.medium))
                }
            }

            // 1. Photo Upload (Optional)
            Section {
                HStack(spacing: 16) {
                    if let selectedImage {
                        selectedImage
                            .resizable()
                            .scaledToFill()
                            .frame(width: 84, height: 84)
                            .clipShape(Circle())
                    } else {
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .frame(width: 84, height: 84)
                            .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        PhotosPicker(selection: $selectedItem, matching: .images) {
                            Label(
                                selectedImage == nil ? "Upload Photo" : "Change Photo",
                                systemImage: "photo.on.rectangle"
                            )
                        }
                        .buttonStyle(.borderedProminent)

                        if selectedImage != nil {
                            Button("Remove Photo", role: .destructive) {
                                removePhoto()
                            }
                            .buttonStyle(.borderless)
                            .font(.subheadline)
                        }
                    }
                }
                .padding(.vertical, 4)
            } header: {
                Text("Profile Photo (Optional)")
            }

            // 2. Personal Information
            Section {
                validatedTextField(
                    label: "First Name *",
                    placeholder: "Enter first name",
                    text: $firstName,
                    error: firstNameError
                )

                validatedTextField(
                    label: "Middle Name",
                    placeholder: "Enter middle name (optional)",
                    text: $middleName,
                    error: middleNameError
                )

                validatedTextField(
                    label: "Last Name *",
                    placeholder: "Enter last name",
                    text: $lastName,
                    error: lastNameError
                )

                VStack(alignment: .leading, spacing: 4) {
                    DatePicker(
                        "Date of Birth *",
                        selection: $dob,
                        in: ...Date(),
                        displayedComponents: .date
                    )

                    LabeledContent("Age") {
                        Text("\(calculatedAge) years")
                            .foregroundStyle(dobError == nil ? Color.secondary : Color.red)
                    }

                    if let dobError {
                        errorText(dobError)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Picker("Gender *", selection: $gender) {
                        ForEach(Gender.allCases) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }

                    if let genderError {
                        errorText(genderError)
                    }
                }
            } header: {
                Text("Personal Details")
            }

            // 3. Contact Information
            Section {
                validatedTextField(
                    label: "Email ID *",
                    placeholder: "name@example.com",
                    text: $email,
                    error: emailError
                )

                validatedTextField(
                    label: "Phone Number *",
                    placeholder: "+91 9876543210",
                    text: $phoneNumber,
                    error: phoneError
                )
            } header: {
                Text("Contact Details")
            }

            // 4. Address Information
            Section {
                validatedTextField(
                    label: "Address Line 1 *",
                    placeholder: "House / Flat / Building",
                    text: $addressLine1,
                    error: addressLine1Error
                )

                validatedTextField(
                    label: "Address Line 2",
                    placeholder: "Street / Area (optional)",
                    text: $addressLine2,
                    error: nil
                )

                validatedTextField(
                    label: "Address Line 3",
                    placeholder: "Landmark (optional)",
                    text: $addressLine3,
                    error: nil
                )

                validatedTextField(
                    label: "City *",
                    placeholder: "Enter city",
                    text: $city,
                    error: cityError
                )

                validatedTextField(
                    label: "State *",
                    placeholder: "Enter state",
                    text: $state,
                    error: stateError
                )

                VStack(alignment: .leading, spacing: 4) {
                    Picker("Country *", selection: $country) {
                        ForEach(CountryOption.allCases) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }

                    if let countryError {
                        errorText(countryError)
                    }
                }

                if country == .other {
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
            } header: {
                Text("Address Details")
            } footer: {
                Text("Fields marked with * are mandatory.")
            }

            // 5. Submit / Update Action
            Section {
                Button {
                    submitForm()
                } label: {
                    Text(editingProfileID == nil ? "Submit Registration" : "Update Registration")
                        .frame(maxWidth: .infinity)
                        .fontWeight(.semibold)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }
        }
        .formStyle(.grouped)
    }

    // MARK: - Saved Profiles List (Edit & Delete)

    private var savedProfilesList: some View {
        Group {
            if profiles.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "person.text.rectangle")
                        .font(.system(size: 48))
                        .foregroundStyle(.secondary)
                    Text("No Registrations Yet")
                        .font(.headline)
                    Text("Submit the registration form to view, edit, or delete saved profiles.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    Button("Create Registration") {
                        activeTab = .form
                    }
                    .buttonStyle(.borderedProminent)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(profiles) { profile in
                        profileRow(profile)
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    confirmDelete(profile)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }

                                Button {
                                    startEditing(profile)
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(.blue)
                            }
                    }
                }
            }
        }
    }

    private func profileRow(_ profile: RegistrationProfile) -> some View {
        HStack(alignment: .top, spacing: 12) {
            if let data = profile.photoData, let image = makeImage(from: data) {
                image
                    .resizable()
                    .scaledToFill()
                    .frame(width: 52, height: 52)
                    .clipShape(Circle())
            } else {
                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .frame(width: 52, height: 52)
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(profile.fullName)
                    .font(.headline)

                Text("\(profile.age) yrs • \(profile.gender.rawValue)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text("\(profile.email) • \(profile.phoneNumber)")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text("\(profile.city), \(profile.state), \(profile.resolvedCountry) - \(profile.pincode)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            HStack(spacing: 8) {
                Button {
                    startEditing(profile)
                } label: {
                    Image(systemName: "pencil")
                }
                .buttonStyle(.bordered)
                .help("Edit registration")

                Button(role: .destructive) {
                    confirmDelete(profile)
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.bordered)
                .help("Delete registration")
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Reusable Field Builder

    private func validatedTextField(
        label: String,
        placeholder: String,
        text: Binding<String>,
        error: String?
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)

            TextField("", text: text, prompt: Text(placeholder))
                .labelsHidden()

            if let error {
                errorText(error)
            }
        }
        .padding(.vertical, 2)
    }

    private func errorText(_ message: String) -> some View {
        Text(message)
            .font(.caption)
            .foregroundStyle(.red)
    }

    // MARK: - Computed Properties & Validation

    private var calculatedAge: Int {
        Calendar.current.dateComponents([.year], from: dob, to: Date()).year ?? 0
    }

    private var firstNameError: String? {
        guard hasAttemptedSubmit else { return nil }
        let value = firstName.trimmed
        if value.isEmpty { return "First name is required." }
        if value.count < 2 { return "First name must be at least 2 characters." }
        if !matches(value, pattern: #"^[\p{L} .'-]+$"#) {
            return "First name can only contain letters."
        }
        return nil
    }

    private var middleNameError: String? {
        guard hasAttemptedSubmit else { return nil }
        let value = middleName.trimmed
        if value.isEmpty { return nil } // Optional
        if !matches(value, pattern: #"^[\p{L} .'-]+$"#) {
            return "Middle name can only contain letters."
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

    private var dobError: String? {
        guard hasAttemptedSubmit else { return nil }
        if dob > Date() { return "Date of birth cannot be in the future." }
        if calculatedAge < 13 { return "Minimum age for registration is 13 years." }
        if calculatedAge > 120 { return "Please enter a valid date of birth." }
        return nil
    }

    private var genderError: String? {
        guard hasAttemptedSubmit else { return nil }
        return gender == .unselected ? "Please select a gender." : nil
    }

    private var emailError: String? {
        guard hasAttemptedSubmit else { return nil }
        let value = email.trimmed
        if value.isEmpty { return "Email ID is required." }
        if !matches(value, pattern: #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#) {
            return "Please enter a valid email address."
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
            return "Enter a valid phone number (10–15 digits)."
        }
        return nil
    }

    private var addressLine1Error: String? {
        guard hasAttemptedSubmit else { return nil }
        let value = addressLine1.trimmed
        if value.isEmpty { return "Address Line 1 is required." }
        if value.count < 5 { return "Address Line 1 must be at least 5 characters." }
        return nil
    }

    private var cityError: String? {
        guard hasAttemptedSubmit else { return nil }
        let value = city.trimmed
        if value.isEmpty { return "City is required." }
        if !matches(value, pattern: #"^[\p{L} .'-]{2,}$"#) {
            return "Please enter a valid city name."
        }
        return nil
    }

    private var stateError: String? {
        guard hasAttemptedSubmit else { return nil }
        let value = state.trimmed
        if value.isEmpty { return "State is required." }
        if !matches(value, pattern: #"^[\p{L} .'-]{2,}$"#) {
            return "Please enter a valid state name."
        }
        return nil
    }

    private var countryError: String? {
        guard hasAttemptedSubmit else { return nil }
        return country == .unselected ? "Please select a country." : nil
    }

    private var customCountryError: String? {
        guard hasAttemptedSubmit, country == .other else { return nil }
        let value = customCountry.trimmed
        if value.isEmpty { return "Please enter your country name." }
        return nil
    }

    private var pincodeError: String? {
        guard hasAttemptedSubmit else { return nil }
        let value = pincode.trimmed
        if value.isEmpty { return "Pincode / Postal Code is required." }
        if country == .india {
            if !matches(value, pattern: #"^[1-9][0-9]{5}$"#) {
                return "Indian pincode must be 6 digits and cannot start with 0."
            }
        } else if !matches(value, pattern: #"^[A-Za-z0-9 -]{4,10}$"#) {
            return "Postal code must be 4–10 letters or digits."
        }
        return nil
    }

    private var isFormValid: Bool {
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
        ].allSatisfy { $0 == nil }
    }

    // MARK: - Actions

    private func submitForm() {
        hasAttemptedSubmit = true
        statusBanner = nil

        guard isFormValid else { return }

        let profile = RegistrationProfile(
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
           let index = profiles.firstIndex(where: { $0.id == editingID }) {
            profiles[index] = profile
            resetForm()
            statusBanner = "Registration updated for \(profile.fullName)."
        } else {
            profiles.insert(profile, at: 0)
            resetForm()
            statusBanner = "Registration saved for \(profile.fullName)."
        }
    }

    private func startEditing(_ profile: RegistrationProfile) {
        editingProfileID = profile.id
        photoData = profile.photoData
        selectedImage = profile.photoData.flatMap(makeImage(from:))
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

    private func confirmDelete(_ profile: RegistrationProfile) {
        profileToDelete = profile
        showDeleteAlert = true
    }

    private func deleteProfile(_ profile: RegistrationProfile) {
        profiles.removeAll { $0.id == profile.id }
        if editingProfileID == profile.id {
            resetForm()
        }
        profileToDelete = nil
    }

    private func removePhoto() {
        selectedItem = nil
        photoData = nil
        selectedImage = nil
    }

    private func resetForm() {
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

    // MARK: - Helpers

    private func matches(_ value: String, pattern: String) -> Bool {
        value.range(of: pattern, options: .regularExpression) != nil
    }

    private func makeImage(from data: Data) -> Image? {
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

private extension String {
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

#Preview {
    RegistrationView()
}
