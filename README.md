# ERS Car / Deer Accident Callout

This is a simple Car/Deer Accident. It is a very common call for any rural jurisdiction. 

Two Outcomes 
1. Vehicle Totaled (will require a tow)
2. Vehicle Drivable (no tow needed)

Both outcomes will require Animal Control to respond for the Deer. If any problems I am more than happy to fix it via a Development Ticket in my Discord. 

### INSTALLATION ###
To install this Callout, follow these steps in order:
1. Go to your ERS Folder
2. Open your "Callouts" folder
3. Open your "plugins" folder
4. Drag and drop "callout_car_deer_accident" into your plugins folder.
5. Restart resource / server.

### UPDATING CALLOUT LOCATIONS ###
To do this, first open the "callout_car_deer_accident" file, and you will see several lines that look like this:
[1] = vector3(209.56, 3258.17, 41.67),
This is formatted like this:
[{Callout Number}] = vector3({X-Axis}, {Y-Axis}, {Z-Axis})
To add a location, add another line with the coordinates you would like the callout to spawn at.
