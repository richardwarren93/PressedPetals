export default function PaperCard({ children, className = '', style = {}, onClick }) {
  return (
    <div
      className={`paper-card ${className}`}
      style={style}
      onClick={onClick}
      role={onClick ? 'button' : undefined}
      tabIndex={onClick ? 0 : undefined}
    >
      {children}
    </div>
  );
}
