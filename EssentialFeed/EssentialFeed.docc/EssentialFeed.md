# ``EssentialFeed``

<!--@START_MENU_TOKEN@-->Summary<!--@END_MENU_TOKEN@-->

## Overview

<!--@START_MENU_TOKEN@-->Text<!--@END_MENU_TOKEN@-->

## Topics

### <!--@START_MENU_TOKEN@-->Group<!--@END_MENU_TOKEN@-->

- <!--@START_MENU_TOKEN@-->``Symbol``<!--@END_MENU_TOKEN@-->

### Cache Feed Use Case

#### Data: 
- Feed Items

#### Primary Course (happy path):
1. Execute "Save Feed Items" command with the above data.
2. System deletes old cache data. 
3. System encodes feed items. 
4. System timestamps the new cache. 
5. System saves new cache data. 
6. System delivers a success message. 

#### Deleting error course (sad path):
1. System delivers error.

#### Saving error course (sad path):
1. System delivers error. 
