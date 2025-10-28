enum ViewType  {
  LIST,
  COMPACT,
  STACKED,
  DETAILED,
}


enum CalendarFilterType {
  compact(svgPath: 'assets/icons/compactview.svg', displayName: "Compact", viewType: ViewType.COMPACT),
  stacked(svgPath : 'assets/icons/stackedview.svg', displayName: "Stacked", viewType: ViewType.STACKED),
  details(svgPath: 'assets/icons/detailsview.svg', displayName: "Details", viewType: ViewType.DETAILED),
  list(svgPath: 'assets/icons/listview.svg', displayName :"List", viewType: ViewType.LIST);

  final String svgPath;
  final String displayName;
  final ViewType viewType;

  const CalendarFilterType({required this.svgPath, required this.displayName, required this.viewType});
}

