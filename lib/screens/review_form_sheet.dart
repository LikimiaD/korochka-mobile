import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/data/validation.dart';
import 'package:korochka/models/product.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/product_image.dart';
import 'package:material_ui/material_ui.dart';

const double reviewPhotoSize = 56;

class ReviewFormSheet extends StatefulWidget {
  const ReviewFormSheet({
    super.key,
    required this.store,
    required this.product,
  });

  final BakeryStore store;
  final Product product;

  @override
  State<ReviewFormSheet> createState() => _ReviewFormSheetState();
}

class _ReviewFormSheetState extends State<ReviewFormSheet> {
  int _rating = 0;
  String _text = '';
  String? _ratingError;
  String? _textError;

  void _chooseRating(int rating) {
    setState(() {
      _rating = rating;
      _ratingError = null;
    });
  }

  void _submitReview() {
    setState(() {
      _ratingError = null;
      _textError = null;
      if (_rating == 0) {
        _ratingError = 'Поставьте оценку';
      }
      if (!isValidReviewText(_text)) {
        _textError = 'Напишите пару слов';
      }
    });
    if (_ratingError != null || _textError != null) {
      return;
    }
    final added = widget.store.addReview(
      productId: widget.product.id,
      rating: _rating,
      text: _text,
    );
    final message = added ? 'Спасибо за отзыв' : 'Не удалось сохранить отзыв';
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final ratingError = _ratingError;
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        0,
        AppSpacing.l,
        AppSpacing.l,
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: keyboardHeight),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s,
          children: [
            Text('Ваш отзыв', style: text.headlineSmall),
            _buildProduct(),
            _buildStars(),
            if (ratingError != null)
              Text(
                ratingError,
                style: text.bodySmall?.copyWith(color: theme.colorScheme.error),
                textAlign: TextAlign.center,
              ),
            Text('Отзыв', style: text.labelLarge),
            TextField(
              key: const Key('review_field'),
              maxLines: 3,
              decoration: InputDecoration(errorText: _textError),
              onChanged: (value) => _text = value,
            ),
            FilledButton(
              key: const Key('review_submit'),
              onPressed: _submitReview,
              child: const Text('Отправить отзыв'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProduct() {
    return Row(
      spacing: AppSpacing.m,
      children: [
        ProductImage(product: widget.product, size: reviewPhotoSize),
        Expanded(
          child: Text(
            widget.product.name,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
      ],
    );
  }

  Widget _buildStars() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var star = 1; star <= 5; star++)
          IconButton(
            key: Key('star_$star'),
            onPressed: () => _chooseRating(star),
            icon: Icon(star <= _rating ? Icons.star : Icons.star_border),
            color: Theme.of(context).colorScheme.tertiary,
            iconSize: 36,
          ),
      ],
    );
  }
}
