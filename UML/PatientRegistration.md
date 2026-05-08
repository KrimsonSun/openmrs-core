# Patient Registration Process (PlantUML)

This file contains the PlantUML sequence diagram code for the patient registration process in OpenMRS.

```plantuml
@startuml
title Patient Registration Process (OpenMRS)

actor "Registration Clerk" as Clerk
participant "OpenMRS Platform" as Platform
database "MariaDB" as DB

== 1. Identity Search ==
Clerk -> Platform : Search Patient (Name, Gender, etc.)
Platform -> DB : Query Similar Records
DB --> Platform : List of Matches
Platform --> Clerk : Display Matches

alt Match Found
    Clerk -> Platform : Select Existing Patient
    Platform --> Clerk : Load Patient Dashboard
else No Match
    == 2. Demographic Entry ==
    Clerk -> Platform : Enter Name, Gender, Birthdate
    
    == 3. Identifier Assignment ==
    Clerk -> Platform : Assign/Generate Patient ID
    
    == 4. Contact Information ==
    Clerk -> Platform : Enter Address & Phone
    
    == 5. Record Persistence ==
    Clerk -> Platform : Confirm & Save
    Platform -> DB : Create Person & Patient Records
    DB --> Platform : Success
    Platform --> Clerk : Registration Complete
end

@enduml
```
