# Unit 6: CICT Organization Fair App

## EXPLAIN answers

### E1 — Keeping membership state in one place

`HomeShell` owns the membership map because the Orgs, My Orgs, and Schedule screens all need the same joined organization data. The Orgs screen reports new memberships to the shell, while the other screens receive the current memberships to display or highlight. Keeping the map in one shared parent prevents the screens from maintaining conflicting copies. See [`home_shell.dart`](lib/screens/home_shell.dart#L25) and how it passes the data to each screen at [lines 37–50](lib/screens/home_shell.dart#L37).

### E2 — Preserving tab state

`IndexedStack` keeps each tab's widget in the tree and shows the one at the selected index. Since the Orgs screen is not disposed when another tab is selected, its search controller and query remain available when the user returns. See [`home_shell.dart`](lib/screens/home_shell.dart#L56).

### E3 — Closing the drawer before opening About

The drawer is a route layered over the current screen. Calling `Navigator.pop` closes that route first, and `Navigator.pushNamed` then opens the About page, so returning from About does not leave the drawer covering the app. See [`org_list_screen.dart`](lib/screens/org_list_screen.dart#L129).

### E4 — Using Wrap for category chips

`Wrap` places chips on another line when they no longer fit in the available width. A `Row` keeps its children on one line and can overflow on narrow screens. See [`org_list_screen.dart`](lib/screens/org_list_screen.dart#L250).

### E5 — Responsive grid column math

The grid reserves 8 pixels of padding on each side and allows each tile to be at most 200 pixels wide, with an 8-pixel gap between columns. On a 360-pixel screen, the grid has 344 pixels: `ceil(344 / 208) = 2` columns, each `(344 − 8) / 2 = 168` pixels wide. On a 1000-pixel screen, it has 984 pixels: `ceil(984 / 208) = 5` columns, each `(984 − 32) / 5 = 190.4` pixels wide. See [`org_list_screen.dart`](lib/screens/org_list_screen.dart#L281).

### E6 — Matching tab counts

The `DefaultTabController` length, number of `TabBar` tabs, and number of `TabBarView` children must all match so every tab has a corresponding page. Here, all three counts are three: About, Officers, and Events. A mismatch can cause a runtime assertion or leave a tab without a matching view. See [`org_detail_screen.dart`](lib/screens/org_detail_screen.dart#L32).

### E7 — Checking the dialog result

`showDialog<bool>` returns a nullable boolean because the dialog can be dismissed without choosing either button. Cancel returns `false`, Leave returns `true`, and a dismissal can return `null`; checking `confirmed == true` removes the membership only after an explicit confirmation. See [`my_orgs_screen.dart`](lib/screens/my_orgs_screen.dart#L26) and [the confirmation check at line 42](lib/screens/my_orgs_screen.dart#L42).

### E8 — Using Table for the schedule

`Table` keeps the Time, Booth, and Org columns aligned across schedule rows, and its column widths can be set once for the whole table. Separate `Row` widgets inside a `Column` size their contents independently, so the columns may not line up. See [`schedule_screen.dart`](lib/screens/schedule_screen.dart#L50).

## Submission evidence

The assignment instructions also ask for screenshots showing the app working. Add the requested screenshots to the submission materials before uploading the project.
