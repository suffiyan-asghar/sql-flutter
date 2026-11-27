import 'package:activity/settings_service.dart';

@override
void initState() {
  super.initState();
  context.read<ProductBloc>().add(LoadProducts());
  SettingsService().getLastCategory().then(cat){
    if (cat != null){
      context.read<ProductBloc>().add(FilterByCategory(cat));
    }
    // Inside the ChoiceChip's onSelected:
onSelected: (_) {
 context.read<ProductBloc>().add(FilterByCategory(category));
 SettingsService().setLastCateg
  }
}