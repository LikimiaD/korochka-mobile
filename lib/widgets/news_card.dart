import 'package:korochka/models/news.dart';
import 'package:korochka/models/product.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/product_image.dart';
import 'package:material_ui/material_ui.dart';

const double newsPhotoHeight = 96;

class NewsCard extends StatelessWidget {
  const NewsCard({
    super.key,
    required this.news,
    required this.product,
    required this.onTap,
  });

  final News news;
  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s,
            children: [
              SizedBox(
                height: newsPhotoHeight,
                child: ProductImage(product: product, size: newsPhotoHeight),
              ),
              Text(news.title, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
      ),
    );
  }
}
