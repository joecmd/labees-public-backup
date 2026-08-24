/// A single selectable target (brand / product / category) for the banner
/// "Tap target" picker. Deliberately tiny — the picker only needs the id to
/// store on the banner and a human label to show in the dropdown.
class BannerTargetOption {
  final String id;
  final String name;

  const BannerTargetOption({required this.id, required this.name});
}
