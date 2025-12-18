# DOT (Graphviz) Output

The DOT format can be used to generate visual diagrams using Graphviz.

## Example Output

See [dot_output.dot](./dot_output.dot) for the full example.

## How to Generate Images

### Install Graphviz

```bash
# macOS
brew install graphviz

# Ubuntu/Debian
sudo apt-get install graphviz

# Windows
# Download from https://graphviz.org/download/
```

### Generate PNG Image

```bash
dot -Tpng dot_output.dot -o blast_radius.png
```

### Generate SVG Image

```bash
dot -Tsvg dot_output.dot -o blast_radius.svg
```

### Generate PDF

```bash
dot -Tpdf dot_output.dot -o blast_radius.pdf
```

## From Rails

Generate a DOT file from your Rails application:

```ruby
# In Rails console
output = User.blast_radius(format: :dot)
File.write('user_dependencies.dot', output)
```

Or using rake task:

```bash
rails blast_radius:visualize[User,dot] > user_dependencies.dot
dot -Tpng user_dependencies.dot -o user_dependencies.png
```

## Diagram Explanation

- **Boxes**: Represent models
- **Arrows**: Represent associations
- **Labels**: Show association name and dependent type
- **Direction**: Left to right (LR) showing cascade flow
